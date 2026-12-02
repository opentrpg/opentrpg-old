import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/core/ui/breakdown.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../dnd5e_characters_controller.dart';
import '../../models.dart';
import 'combat_rows.dart';
import 'combat_support.dart';
import 'vitals_section.dart' show ConditionsPanel;

Dnd5eCharacterController _controller(WidgetRef ref, CharacterDetail character) =>
    ref.read(dnd5eCharacterControllerProvider(character.id).notifier);

/// The "Estado" tab of the combat view: first the states of the character
/// ("Condiciones", [ConditionsPanel]: the chips with "+" to add one), then
/// one row per stat with its full name, armor class, initiative (with its
/// roll), speed, passive perception, proficiency bonus, and the inspiration and
/// desperation points ([PointsRow]). Each value opens its breakdown
/// ([StatValue]).
class CombatStatusSection extends ConsumerWidget {
  const CombatStatusSection({
    super.key,
    required this.character,
    required this.canEdit,
    this.isDm = false,
    this.conditions = true,
  });

  final CharacterDetail character;
  final bool canEdit;

  /// The viewer is a DM: gives and takes points.
  final bool isDm;

  /// Whether the conditions lead the tab (on a wide screen they are fixed in
  /// the left column instead).
  final bool conditions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (conditions)
          CombatGroup(
            key: const Key('combat-conditions'),
            title: 'Condiciones',
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: ConditionsPanel(character: character, canEdit: canEdit),
              ),
            ],
          ),
        _StatsGroup(character: character, canEdit: canEdit, isDm: isDm),
      ],
    );
  }
}

/// The six stats of the "Estado" tab.
class _StatsGroup extends ConsumerWidget {
  const _StatsGroup({required this.character, required this.canEdit, required this.isDm});

  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = character;
    final sheet = c.sheet;
    final tokens = context.tokens;
    return CombatGroup(
      key: const Key('combat-stats-grid'),
      title: 'Estado',
      children: [
        _StatRow(
          key: const Key('combat-ac'),
          statKey: 'armorClass',
          label: 'Clase de Armadura',
          value: '${sheet.armorClass}',
          breakdown: sheet.breakdown('armorClass'),
        ),
        _StatRow(
          key: const Key('combat-initiative'),
          statKey: 'initiative',
          label: 'Iniciativa',
          value: formatModifier(sheet.initiative),
          breakdown: sheet.breakdown('initiative'),
          trailing: IconButton(
            key: const Key('roll-initiative'),
            tooltip: 'Tirar iniciativa',
            visualDensity: VisualDensity.compact,
            onPressed: () =>
                rollAndShow(context, d20Expression(sheet.initiative), label: 'Iniciativa'),
            icon: AppIcon(AppIcons.d20, size: 20, color: Theme.of(context).colorScheme.primary),
          ),
        ),
        _StatRow(
          key: const Key('combat-speed'),
          statKey: 'speed',
          label: 'Velocidad',
          value: '${sheet.speed} pies',
          breakdown: sheet.breakdown('speed'),
        ),
        _StatRow(
          key: const Key('combat-perception'),
          statKey: 'passivePerception',
          label: 'Percepción pasiva',
          value: '${sheet.passivePerception}',
          breakdown: sheet.breakdown('passivePerception'),
        ),
        _StatRow(
          key: const Key('combat-proficiency'),
          statKey: 'proficiencyBonus',
          label: 'Bonificador de competencia',
          value: formatModifier(sheet.proficiencyBonus),
          breakdown: sheet.breakdown('proficiencyBonus'),
        ),
        // The inspiration is the player's resource of the turn: it may be gold.
        ReservedGold(
          key: const Key('inspiration'),
          reason: GoldReason.turn,
          child: PointsRow(
            key: const Key('combat-inspiration'),
            id: 'inspiration',
            label: 'Inspiración',
            points: c.inspirationPoints,
            color: c.inspirationPoints > 0 ? tokens.oldGold : null,
            // The DM gives it; the player (or the DM) spends it.
            canGive: isDm,
            canSpend: canEdit,
            spendLabel: 'Gastar: ventaja',
            spentMessage: 'Inspiración gastada: tu próxima tirada va con ventaja.',
            onChanged: (n) => runCombat(
              context,
              () => _controller(ref, c).patchCombat(CombatPatch(inspirationPoints: n)),
            ),
          ),
        ),
        PointsRow(
          key: const Key('combat-desperation'),
          id: 'desperation',
          label: 'Desesperación',
          points: c.desperationPoints,
          color: c.desperationPoints > 0 ? tokens.blood : null,
          // The DM's alone: the opposite of inspiration.
          canGive: isDm,
          canSpend: isDm,
          spendLabel: 'Aplicar: desventaja',
          spentMessage: 'Desesperación aplicada: la próxima tirada va con desventaja.',
          onChanged: (n) => runCombat(
            context,
            () => _controller(ref, c).patchCombat(CombatPatch(desperationPoints: n)),
          ),
        ),
      ],
    );
  }
}

/// A row of [CombatStatusSection]: the full name on the left, the value (with
/// its breakdown) on the right and, before it, an optional [trailing] control.
class _StatRow extends StatelessWidget {
  const _StatRow({
    super.key,
    required this.statKey,
    required this.label,
    required this.value,
    this.breakdown,
    this.trailing,
  });

  final String statKey;
  final String label;
  final String value;
  final ValueBreakdown? breakdown;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = numericStyle(theme.textTheme.titleMedium);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          ?trailing,
          StatValue(
            statKey: statKey,
            title: label,
            text: value,
            breakdown: breakdown,
            style: style,
          ),
        ],
      ),
    );
  }
}

/// Points of the character (inspiration, desperation): how many, "−" and "+"
/// for whoever gives them, and the button that spends one, saying what it
/// does to the next roll.
class PointsRow extends StatelessWidget {
  const PointsRow({
    super.key,
    required this.id,
    required this.label,
    required this.points,
    required this.canGive,
    required this.canSpend,
    required this.spendLabel,
    required this.spentMessage,
    required this.onChanged,
    this.color,
  });

  /// Prefix of the keys of its controls (`inspiration-plus`…).
  final String id;
  final String label;
  final int points;
  final bool canGive;
  final bool canSpend;
  final String spendLabel;
  final String spentMessage;
  final ValueChanged<int> onChanged;
  final Color? color;

  static const max = 20;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
          if (canSpend && points > 0)
            TextButton(
              key: Key('$id-spend'),
              onPressed: () {
                onChanged(points - 1);
                showAppMessage(context, spentMessage, key: Key('$id-spent'));
              },
              child: Text(spendLabel),
            ),
          if (canGive)
            IconButton(
              key: Key('$id-minus'),
              tooltip: 'Quitar un punto de ${label.toLowerCase()}',
              visualDensity: VisualDensity.compact,
              onPressed: points > 0 ? () => onChanged(points - 1) : null,
              icon: const Icon(Icons.remove),
            ),
          SizedBox(
            width: 32,
            child: Text(
              '$points',
              key: Key('$id-value'),
              textAlign: TextAlign.center,
              style: numericStyle(theme.textTheme.titleMedium)?.copyWith(color: color),
            ),
          ),
          if (canGive)
            IconButton(
              key: Key('$id-plus'),
              tooltip: 'Dar un punto de ${label.toLowerCase()}',
              visualDensity: VisualDensity.compact,
              onPressed: points < max ? () => onChanged(points + 1) : null,
              icon: const Icon(Icons.add),
            ),
        ],
      ),
    );
  }
}
