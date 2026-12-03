import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/breakdown.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../dnd5e_characters_controller.dart';
import '../../models.dart';
import 'combat_rows.dart';
import 'combat_stat_row.dart';
import 'combat_support.dart';
import 'points_row.dart';
import 'vitals_section.dart' show ConditionsPanel;
import '../../../dice/d20_rolls.dart';

export 'combat_stat_row.dart';
export 'points_row.dart';

Dnd5eCharacterController _controller(WidgetRef ref, CharacterDetail character) =>
    ref.read(dnd5eCharacterControllerProvider(character.id).notifier);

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

  final bool isDm;

  final bool conditions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (conditions)
          CombatGroup(
            key: const Key('combat-conditions'),
            title: l.combatStatusConditions,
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

class _StatsGroup extends ConsumerWidget {
  const _StatsGroup({required this.character, required this.canEdit, required this.isDm});

  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = character;
    final sheet = c.sheet;
    final tokens = context.tokens;
    return CombatGroup(
      key: const Key('combat-stats-grid'),
      title: l.combatStatusTitle,
      children: [
        CombatStatRow(
          key: const Key('combat-ac'),
          statKey: 'armorClass',
          label: l.combatStatusArmorClass,
          value: '${sheet.armorClass}',
          breakdown: sheet.breakdown('armorClass'),
        ),
        CombatStatRow(
          key: const Key('combat-initiative'),
          statKey: 'initiative',
          label: l.combatStatusInitiative,
          value: formatModifier(sheet.initiative),
          breakdown: sheet.breakdown('initiative'),
          trailing: IconButton(
            key: const Key('roll-initiative'),
            tooltip: l.combatStatusRollInitiative,
            visualDensity: VisualDensity.compact,
            onPressed: () => rollAndShow(
              context,
              d20Expression(sheet.initiative),
              label: l.combatStatusInitiative,
            ),
            icon: AppIcon(AppIcons.dice, size: 20, color: Theme.of(context).colorScheme.primary),
          ),
        ),
        CombatStatRow(
          key: const Key('combat-speed'),
          statKey: 'speed',
          label: l.combatStatusSpeed,
          value: l.combatStatusFeet(sheet.speed),
          breakdown: sheet.breakdown('speed'),
        ),
        CombatStatRow(
          key: const Key('combat-perception'),
          statKey: 'passivePerception',
          label: l.combatStatusPassivePerception,
          value: '${sheet.passivePerception}',
          breakdown: sheet.breakdown('passivePerception'),
        ),
        CombatStatRow(
          key: const Key('combat-proficiency'),
          statKey: 'proficiencyBonus',
          label: l.combatStatusProficiencyBonus,
          value: formatModifier(sheet.proficiencyBonus),
          breakdown: sheet.breakdown('proficiencyBonus'),
        ),
        ReservedGold(
          key: const Key('inspiration'),
          reason: GoldReason.turn,
          child: PointsRow(
            key: const Key('combat-inspiration'),
            id: 'inspiration',
            label: l.combatStatusInspiration,
            removeTooltip: l.combatStatusInspirationRemove,
            giveTooltip: l.combatStatusInspirationGive,
            points: c.inspirationPoints,
            max: c.inspirationMax,
            color: c.inspirationPoints > 0 ? tokens.oldGold : null,
            canGive: isDm,
            canSpend: canEdit,
            spendLabel: l.combatStatusInspirationSpend,
            spentMessage: l.combatStatusInspirationSpent,
            onChanged: (n) => runCombat(
              context,
              () => _controller(ref, c).patchCombat(CombatPatch(inspirationPoints: n)),
            ),
          ),
        ),
        if (c.desperationPoints case final int desperation)
          PointsRow(
            key: const Key('combat-desperation'),
            id: 'desperation',
            label: l.combatStatusDesperation,
            removeTooltip: l.combatStatusDesperationRemove,
            giveTooltip: l.combatStatusDesperationGive,
            points: desperation,
            max: c.desperationMax ?? desperation,
            color: desperation > 0 ? tokens.blood : null,
            canGive: isDm,
            canSpend: isDm,
            spendLabel: l.combatStatusDesperationSpend,
            spentMessage: l.combatStatusDesperationSpent,
            onChanged: (n) => runCombat(
              context,
              () => _controller(ref, c).patchCombat(CombatPatch(desperationPoints: n)),
            ),
          ),
      ],
    );
  }
}
