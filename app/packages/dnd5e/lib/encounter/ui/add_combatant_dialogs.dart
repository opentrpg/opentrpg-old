import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../catalog/data/beast_models.dart';
import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/ui/beast_page.dart' show creatureTypeLabel;
import '../../session/party_controller.dart';
import '../../session/party_models.dart';

/// A creature of the campaign's compendium and how many of it.
typedef CreaturePick = ({String index, int count});

/// "+ Monstruo": search the creatures of the campaign's compendium (any type)
/// and pick one, with how many to add.
Future<CreaturePick?> pickCreature(BuildContext context, String campaignId) =>
    showDialog<CreaturePick>(
      context: context,
      builder: (_) => _CreatureDialog(campaignId: campaignId),
    );

class _CreatureDialog extends ConsumerStatefulWidget {
  const _CreatureDialog({required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<_CreatureDialog> createState() => _CreatureDialogState();
}

class _CreatureDialogState extends ConsumerState<_CreatureDialog> {
  String _query = '';
  BeastSummary? _picked;
  int _count = 1;

  static String _fold(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[áà]'), 'a')
      .replaceAll(RegExp('[éè]'), 'e')
      .replaceAll(RegExp('[íì]'), 'i')
      .replaceAll(RegExp('[óò]'), 'o')
      .replaceAll(RegExp('[úùü]'), 'u');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final creatures = ref.watch(creaturesProvider(widget.campaignId));
    final q = _fold(_query.trim());
    final matches = [
      for (final b in creatures.value ?? const <BeastSummary>[])
        if (q.isEmpty || _fold(b.name).contains(q) || _fold(creatureTypeLabel(b.type)).contains(q)) b,
    ];
    return AlertDialog(
      title: const Text('Añadir monstruo'),
      content: SizedBox(
        width: 460,
        height: 460,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              key: const Key('creature-search'),
              autofocus: true,
              decoration: const InputDecoration(
                hintText: 'Buscar por nombre o tipo',
                prefixIcon: Icon(Icons.search),
                isDense: true,
              ),
              onChanged: (v) => setState(() => _query = v),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: creatures.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Center(
                  child: TextButton(
                    onPressed: () => ref.invalidate(creaturesProvider(widget.campaignId)),
                    child: const Text('No se pudo cargar el compendio. Reintentar'),
                  ),
                ),
                data: (_) => matches.isEmpty
                    ? const Center(child: Text('Ninguna criatura coincide.'))
                    : ListView.builder(
                        itemCount: matches.length,
                        itemBuilder: (context, i) {
                          final b = matches[i];
                          final picked = _picked?.index == b.index;
                          return ListTile(
                            key: Key('creature-option-${b.index}'),
                            dense: true,
                            selected: picked,
                            selectedTileColor: tokens.stoneRaised,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            title: Text(b.name),
                            subtitle: Text(
                              '${creatureTypeLabel(b.type)} · VD ${b.challengeRatingText} · '
                              'CA ${b.armorClass} · ${b.hitPoints} PG',
                              style: theme.textTheme.bodySmall?.merge(AppTypography.numeric),
                            ),
                            onTap: () => setState(() => _picked = b),
                          );
                        },
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('Cantidad', style: theme.textTheme.labelLarge),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: 'Uno menos',
                  onPressed: _count > 1 ? () => setState(() => _count--) : null,
                  icon: const Icon(Icons.remove),
                ),
                Text('$_count', key: const Key('creature-count'), style: AppTypography.numeric),
                IconButton(
                  tooltip: 'Uno más',
                  onPressed: _count < 20 ? () => setState(() => _count++) : null,
                  icon: const Icon(Icons.add),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          key: const Key('creature-add'),
          onPressed: _picked == null
              ? null
              : () => Navigator.pop(context, (index: _picked!.index, count: _count)),
          child: Text(_count == 1 ? 'Añadir' : 'Añadir $_count'),
        ),
      ],
    );
  }
}

/// "+ PNJ" / "+ Personaje": an active character of the campaign that is not in
/// the fight yet ([npcs]: only the ones without owner; otherwise the players').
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
    final party = ref.watch(partyControllerProvider(campaignId));
    final options = [
      for (final m in party.value ?? const <PartyMember>[])
        if (!inFight.contains(m.id) && (m.ownerUserId == null) == npcs) m,
    ];
    return AlertDialog(
      title: Text(npcs ? 'Añadir PNJ' : 'Añadir personaje'),
      content: SizedBox(
        width: 400,
        child: party.when(
          loading: () => const SizedBox(height: 120, child: Center(child: CircularProgressIndicator())),
          error: (_, _) => const Text('No se pudo cargar el grupo.'),
          data: (_) => options.isEmpty
              ? Text(
                  npcs
                      ? 'No quedan PNJ activos fuera del combate. Los PNJ son los personajes '
                            'de la campaña sin jugador.'
                      : 'Todos los personajes activos ya están en el combate.',
                )
              : ListView(
                  shrinkWrap: true,
                  children: [
                    for (final m in options)
                      ListTile(
                        key: Key('character-option-${m.id}'),
                        title: Text(m.name),
                        subtitle: Text(
                          npcs ? 'PNJ · Nivel ${m.level}' : '${m.ownerDisplayName ?? 'Jugador'} · Nivel ${m.level}',
                        ),
                        onTap: () => Navigator.pop(context, m.id),
                      ),
                  ],
                ),
        ),
      ),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar'))],
    );
  }
}

/// Edits the initiative: a number, "Tirar" (d20 + bonus) or "Borrar".
Future<({int? value})?> editInitiative(BuildContext context, {required String name, required int? current, required int bonus}) =>
    showDialog<({int? value})>(
      context: context,
      builder: (_) => _InitiativeDialog(name: name, current: current, bonus: bonus),
    );

class _InitiativeDialog extends StatefulWidget {
  const _InitiativeDialog({required this.name, required this.current, required this.bonus});

  final String name;
  final int? current;
  final int bonus;

  @override
  State<_InitiativeDialog> createState() => _InitiativeDialogState();
}

class _InitiativeDialogState extends State<_InitiativeDialog> {
  late final _field = TextEditingController(text: widget.current?.toString() ?? '');

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  void _save() {
    final value = int.tryParse(_field.text.trim().replaceAll('−', '-'));
    if (value == null || value < -20 || value > 99) return;
    Navigator.pop(context, (value: value));
  }

  @override
  Widget build(BuildContext context) {
    final bonus = widget.bonus >= 0 ? '+${widget.bonus}' : '−${-widget.bonus}';
    return AlertDialog(
      title: Text('Iniciativa de ${widget.name}'),
      content: TextField(
        key: const Key('initiative-field'),
        controller: _field,
        autofocus: true,
        keyboardType: const TextInputType.numberWithOptions(signed: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[-−0-9]')), LengthLimitingTextInputFormatter(3)],
        decoration: InputDecoration(helperText: 'Bonificador $bonus'),
        style: AppTypography.numeric,
        onSubmitted: (_) => _save(),
      ),
      actions: [
        if (widget.current != null)
          TextButton(
            key: const Key('initiative-clear'),
            onPressed: () => Navigator.pop(context, (value: null)),
            child: const Text('Borrar'),
          ),
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(key: const Key('initiative-save'), onPressed: _save, child: const Text('Guardar')),
      ],
    );
  }
}
