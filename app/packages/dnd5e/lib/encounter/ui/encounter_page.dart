import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/empty_state.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/campaigns/ui/confirm_dialog.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../encounter_controller.dart';
import '../encounter_models.dart';
import 'add_combatant_dialogs.dart';
import 'attitude_controls.dart';
import 'combatant_sheet.dart';
import 'hp_block.dart';
import 'initiative_panel.dart';

/// The fight of a campaign for the DM (phase 45): the initiative on the left
/// and the sheet of the selected combatant on the right; with several
/// selected, one "Cambio de vida" for all of them. Narrow windows show the
/// list alone and open the sheet over it.
class EncounterPage extends ConsumerStatefulWidget {
  const EncounterPage({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<EncounterPage> createState() => _EncounterPageState();
}

class _EncounterPageState extends ConsumerState<EncounterPage> {
  final Set<String> _selected = {};

  /// The attitude the initiative shows, or null for everyone.
  Attitude? _filter;
  String? _anchor;

  static const _wide = 900.0;
  static const _listWidth = 380.0;

  String get _campaignId => widget.campaignId;

  EncounterController get _controller => ref.read(encounterControllerProvider(_campaignId).notifier);

  void _select(Encounter encounter, List<Combatant> visible, Combatant c, SelectMode mode, {required bool wide}) {
    setState(() {
      switch (mode) {
        case SelectMode.single:
          _selected
            ..clear()
            ..add(c.id);
          _anchor = c.id;
        case SelectMode.toggle:
          _selected.contains(c.id) ? _selected.remove(c.id) : _selected.add(c.id);
          _anchor = c.id;
        case SelectMode.range:
          final ids = [for (final v in visible) v.id];
          final from = _anchor == null ? -1 : ids.indexOf(_anchor!);
          final to = ids.indexOf(c.id);
          if (from < 0) {
            _selected.add(c.id);
            _anchor = c.id;
          } else {
            _selected.addAll(ids.sublist(math.min(from, to), math.max(from, to) + 1));
          }
      }
    });
    if (!wide && mode == SelectMode.single) _openSheet(c.id);
  }

  void _openSheet(String combatantId) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => FractionallySizedBox(
        heightFactor: 0.9,
        child: Consumer(
          builder: (context, ref, _) {
            final c = ref.watch(encounterControllerProvider(_campaignId)).value?.byId(combatantId);
            if (c == null) return const SizedBox.shrink();
            return Column(
              children: [
                CombatantSheetHeader(combatant: c),
                Expanded(
                child: CombatantSheetBody(
                  campaignId: _campaignId,
                  combatant: c,
                  attitude: AttitudeSelector(campaignId: _campaignId, combatant: c),
                ),
              ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _editInitiative(Combatant c) async {
    final result = await editInitiative(context, name: c.name, current: c.initiative, bonus: c.initiativeBonus);
    if (result == null || !mounted) return;
    await runTableAction(context, () => _controller.setInitiative(c.id, result.value));
  }

  Future<void> _addCreature() async {
    final pick = await pickCreature(context, _campaignId);
    if (pick == null || !mounted) return;
    await runTableAction(context, () => _controller.addCreature(pick.index, count: pick.count));
  }

  Future<void> _addCharacter(Encounter encounter, {required bool npcs}) async {
    final inFight = {for (final c in encounter.combatants) ?c.characterId};
    final id = await pickCharacter(context, campaignId: _campaignId, inFight: inFight, npcs: npcs);
    if (id == null || !mounted) return;
    await runTableAction(context, () => _controller.addCharacter(id));
  }

  /// d20 + bonus for every creature without initiative (players roll their own dice).
  Future<void> _rollCreatures(Encounter encounter) async {
    final random = math.Random();
    final pending = [for (final c in encounter.combatants) if (c.isCreature && c.initiative == null) c];
    await runTableAction(context, () async {
      for (final c in pending) {
        await _controller.setInitiative(c.id, random.nextInt(20) + 1 + c.initiativeBonus);
      }
    }, success: pending.length == 1 ? 'Iniciativa tirada.' : 'Iniciativa tirada para ${pending.length} monstruos.');
  }

  Future<void> _remove(Combatant c) async {
    await runTableAction(context, () => _controller.remove(c.id), success: '${c.name} salió del combate.');
    if (mounted) setState(() => _selected.remove(c.id));
  }

  Future<void> _end() async {
    final confirmed = await confirmAction(
      context,
      title: 'Terminar combate',
      message: 'Se quitan todos los combatientes y se vuelve a la ronda 1. '
          'Los personajes conservan sus puntos de golpe.',
      confirmLabel: 'Terminar',
    );
    if (!confirmed || !mounted) return;
    await runTableAction(context, _controller.clear, success: 'Combate terminado.');
    if (mounted) setState(_selected.clear);
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(encounterControllerProvider(_campaignId));
    final encounter = async.value;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Combate'),
        actions: [
          if (encounter != null && !encounter.isEmpty) ...[
            _TurnPill(encounter: encounter),
            const SizedBox(width: 8),
            OfflineAware(
              builder: (context, canWrite) => IconButton(
                key: const Key('encounter-previous'),
                tooltip: 'Turno anterior',
                onPressed: canWrite ? () => runTableAction(context, _controller.previousTurn) : null,
                icon: const Icon(Icons.skip_previous),
              ),
            ),
            OfflineAware(
              builder: (context, canWrite) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilledButton(
                  key: const Key('encounter-next'),
                  onPressed: canWrite ? () => runTableAction(context, _controller.nextTurn) : null,
                  child: Text(encounter.activeCombatantId == null ? 'Empezar' : 'Siguiente turno'),
                ),
              ),
            ),
            PopupMenuButton<String>(
              key: const Key('encounter-menu'),
              tooltip: 'Más opciones',
              onSelected: (v) {
                if (v == 'roll') _rollCreatures(encounter);
                if (v == 'end') _end();
              },
              itemBuilder: (_) => [
                const PopupMenuItem(value: 'roll', child: Text('Tirar iniciativa de los monstruos')),
                const PopupMenuItem(value: 'end', child: Text('Terminar combate')),
              ],
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
      body: async.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(describeTableError(error), textAlign: TextAlign.center),
              TextButton(
                onPressed: () => ref.invalidate(encounterControllerProvider(_campaignId)),
                child: const Text('Reintentar'),
              ),
            ],
          ),
        ),
        data: (encounter) => LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= _wide;
            _selected.removeWhere((id) => encounter.byId(id) == null);
            // A filter left without anyone (the last enemy removed) shows everyone again.
            if (_filter != null && !encounter.combatants.any((c) => c.attitude == _filter)) _filter = null;
            final visible = [
              for (final c in encounter.combatants)
                if (_filter == null || c.attitude == _filter) c,
            ];
            final panel = _InitiativeColumn(
              encounter: encounter,
              visible: visible,
              selected: _selected,
              filter: _filter,
              onFilter: (a) => setState(() {
                _filter = a;
                _selected.removeWhere((id) => a != null && encounter.byId(id)?.attitude != a);
              }),
              onSelect: (c, mode) => _select(encounter, visible, c, mode, wide: wide),
              onEditInitiative: _editInitiative,
              onAddCreature: _addCreature,
              onAddNpc: () => _addCharacter(encounter, npcs: true),
              onAddCharacter: () => _addCharacter(encounter, npcs: false),
            );
            if (!wide) return panel;
            return Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SizedBox(width: _listWidth, child: panel),
                const VerticalDivider(width: 1),
                Expanded(child: _detail(encounter)),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _detail(Encounter encounter) {
    final picked = [for (final c in encounter.combatants) if (_selected.contains(c.id)) c];
    if (picked.isEmpty) {
      return const EmptyState(
        title: 'Ningún combatiente elegido',
        icon: AppIcons.users,
        message: 'Elegí un combatiente para ver su hoja. '
            'Con Ctrl o Mayús + clic elegís varios y les cambiás la vida a la vez.',
      );
    }
    if (picked.length == 1) {
      final c = picked.single;
      return Align(
        alignment: Alignment.topLeft,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Column(
            children: [
              CombatantSheetHeader(
                combatant: c,
                trailing: OfflineAware(
                  builder: (context, canWrite) => IconButton(
                    key: Key('combatant-remove-${c.id}'),
                    tooltip: 'Sacar del combate',
                    onPressed: canWrite ? () => _remove(c) : null,
                    icon: const Icon(Icons.close),
                  ),
                ),
              ),
              Expanded(
                child: CombatantSheetBody(
                  campaignId: _campaignId,
                  combatant: c,
                  attitude: AttitudeSelector(campaignId: _campaignId, combatant: c),
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.topLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 640),
        child: ListView(
          padding: const EdgeInsets.all(12),
          children: [
            Text(
              picked.map((c) => c.name).join(', '),
              key: const Key('multi-selection-names'),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            StoneCard(
              margin: EdgeInsets.zero,
              padding: const EdgeInsets.all(12),
              child: HitPointsChangeCard(
                key: ValueKey('hp-card-${picked.map((c) => c.id).join()}'),
                campaignId: _campaignId,
                combatants: picked,
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton(
                key: const Key('encounter-clear-selection'),
                onPressed: () => setState(_selected.clear),
                child: const Text('Quitar selección'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Ronda 3 · Turno de Jefe goblin" (the name in the gold of the turn).
class _TurnPill extends StatelessWidget {
  const _TurnPill({required this.encounter});

  final Encounter encounter;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final active = encounter.active;
    return Container(
      key: const Key('encounter-turn'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: tokens.stoneRaised,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: tokens.rune),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: 'Ronda ${encounter.round}'),
            if (active != null) ...[
              const TextSpan(text: ' · Turno de '),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: ReservedGold(
                  reason: GoldReason.turn,
                  child: Text(
                    active.name,
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: tokens.oldGoldText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ] else
              const TextSpan(text: ' · Sin empezar'),
          ],
        ),
        style: theme.textTheme.labelLarge?.merge(AppTypography.numeric),
      ),
    );
  }
}

/// The left column: "Iniciativa", the list, and the buttons to add combatants.
class _InitiativeColumn extends StatelessWidget {
  const _InitiativeColumn({
    required this.encounter,
    required this.visible,
    required this.selected,
    required this.filter,
    required this.onFilter,
    required this.onSelect,
    required this.onEditInitiative,
    required this.onAddCreature,
    required this.onAddNpc,
    required this.onAddCharacter,
  });

  final Encounter encounter;
  final List<Combatant> visible;
  final Set<String> selected;
  final Attitude? filter;
  final ValueChanged<Attitude?> onFilter;
  final void Function(Combatant, SelectMode) onSelect;
  final ValueChanged<Combatant> onEditInitiative;
  final VoidCallback onAddCreature;
  final VoidCallback onAddNpc;
  final VoidCallback onAddCharacter;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SectionHeader('Iniciativa', padding: EdgeInsets.fromLTRB(16, 12, 16, 8)),
        if (!encounter.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
            child: AttitudeFilter(combatants: encounter.combatants, value: filter, onChanged: onFilter),
          ),
        Expanded(
          child: encounter.isEmpty
              ? const EmptyState(
                  title: 'Nadie en combate',
                  icon: AppIcons.sword,
                  message: 'No hay nadie en combate. Añadí monstruos del compendio, '
                      'PNJ o los personajes del grupo.',
                )
              : InitiativeList(
                  encounter: encounter,
                  combatants: visible,
                  selected: selected,
                  onSelect: onSelect,
                  onEditInitiative: onEditInitiative,
                ),
        ),
        const Divider(height: 1),
        OfflineAware(
          builder: (context, canWrite) => Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    key: const Key('encounter-add-creature'),
                    onPressed: canWrite ? onAddCreature : null,
                    child: const FittedBox(child: Text('+ Monstruo')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('encounter-add-npc'),
                    onPressed: canWrite ? onAddNpc : null,
                    child: const FittedBox(child: Text('+ PNJ')),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('encounter-add-character'),
                    onPressed: canWrite ? onAddCharacter : null,
                    child: const FittedBox(child: Text('+ Personaje')),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
