import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../../session/party_controller.dart';
import '../../session/party_member.dart';
import '../../session/party_models.dart';

Future<List<String>?> pickGroup(
  BuildContext context, {
  required String campaignId,
  required Set<String> inFight,
}) => showDialog<List<String>>(
  context: context,
  builder: (_) => _GroupDialog(campaignId: campaignId, inFight: inFight),
);

class _GroupDialog extends ConsumerStatefulWidget {
  const _GroupDialog({required this.campaignId, required this.inFight});

  final String campaignId;
  final Set<String> inFight;

  @override
  ConsumerState<_GroupDialog> createState() => _GroupDialogState();
}

class _GroupDialogState extends ConsumerState<_GroupDialog> {
  Set<String>? _chosen;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final party = ref.watch(partyControllerProvider(widget.campaignId));
    final out = [
      for (final m in party.value ?? const <PartyMember>[])
        if (!widget.inFight.contains(m.id)) m,
    ];
    final players = [
      for (final m in out)
        if (m.ownerUserId != null) m,
    ];
    final npcs = [
      for (final m in out)
        if (m.ownerUserId == null) m,
    ];
    final chosen = _chosen ?? (party.hasValue ? {for (final m in players) m.id} : <String>{});
    void toggle(String id, bool on) =>
        setState(() => _chosen = on ? {...chosen, id} : ({...chosen}..remove(id)));
    return AlertDialog(
      title: Text(l.addGroupTitle),
      content: SizedBox(
        width: 420,
        child: party.when(
          loading: () =>
              const SizedBox(height: 120, child: Center(child: CircularProgressIndicator())),
          error: (_, _) => Text(l.addCharacterLoadError),
          data: (_) => out.isEmpty
              ? Text(l.addGroupEmpty)
              : ListView(
                  key: const Key('group-list'),
                  shrinkWrap: true,
                  children: [
                    if (players.isNotEmpty) _Heading(l.charactersWindowPlayers),
                    for (final m in players) _tile(l, m, chosen, toggle),
                    if (npcs.isNotEmpty) _Heading(l.charactersWindowNpc),
                    for (final m in npcs) _tile(l, m, chosen, toggle),
                  ],
                ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.addCombatantCancel)),
        FilledButton(
          key: const Key('group-add'),
          onPressed: chosen.isEmpty
              ? null
              : () => Navigator.pop(context, [
                  for (final m in [...players, ...npcs])
                    if (chosen.contains(m.id)) m.id,
                ]),
          child: Text(l.addGroupConfirm(chosen.length)),
        ),
      ],
    );
  }

  Widget _tile(
    Dnd5eLocalizations l,
    PartyMember m,
    Set<String> chosen,
    void Function(String, bool) toggle,
  ) => CheckboxListTile(
    key: Key('group-option-${m.id}'),
    value: chosen.contains(m.id),
    dense: true,
    controlAffinity: ListTileControlAffinity.leading,
    title: Text(m.name),
    subtitle: Text(
      m.ownerUserId == null
          ? l.addCharacterNpcClasses(memberClassesLabel(m, l))
          : l.addCharacterPlayerClasses(m.ownerDisplayName ?? l.addCharacterPlayer, memberClassesLabel(m, l)),
    ),
    onChanged: (on) => toggle(m.id, on ?? false),
  );
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      title,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: context.tokens.boneMuted),
    ),
  );
}
