import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../../session/party_controller.dart';
import '../../session/party_models.dart';

Future<String?> pickCharacter(
  BuildContext context, {
  required String campaignId,
  required Set<String> inFight,
  required bool npcs,
}) => showDialog<String>(
  context: context,
  builder: (_) => _CharacterDialog(campaignId: campaignId, inFight: inFight, npcs: npcs),
);

class _CharacterDialog extends ConsumerWidget {
  const _CharacterDialog({required this.campaignId, required this.inFight, required this.npcs});

  final String campaignId;
  final Set<String> inFight;
  final bool npcs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final kind = npcs ? 'npc' : 'character';
    final party = ref.watch(partyControllerProvider(campaignId));
    final options = [
      for (final m in party.value ?? const <PartyMember>[])
        if (!inFight.contains(m.id) && (m.ownerUserId == null) == npcs) m,
    ];
    return AlertDialog(
      title: Text(l.addCharacterTitle(kind)),
      content: SizedBox(
        width: 400,
        child: party.when(
          loading: () =>
              const SizedBox(height: 120, child: Center(child: CircularProgressIndicator())),
          error: (_, _) => Text(l.addCharacterLoadError),
          data: (_) => options.isEmpty
              ? Text(l.addCharacterEmpty(kind))
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final m in options)
                      ListTile(
                        key: Key('character-option-${m.id}'),
                        title: Text(m.name),
                        subtitle: Text(
                          npcs
                              ? l.addCharacterNpcClasses(memberClassesLabel(m, l))
                              : l.addCharacterPlayerClasses(
                                  m.ownerDisplayName ?? l.addCharacterPlayer,
                                  memberClassesLabel(m, l),
                                ),
                        ),
                        onTap: () => Navigator.pop(context, m.id),
                      ),
                  ],
                ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: Text(l.addCombatantCancel)),
      ],
    );
  }
}
