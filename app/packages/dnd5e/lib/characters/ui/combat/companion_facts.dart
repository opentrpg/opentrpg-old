import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';

import '../../../catalog/domain/catalog_format.dart' show abilityLabel;
import '../../../catalog/ui/rich_fact_row.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/companion_models.dart';
import '../../domain/character_format.dart' show formatModifier, skillLabel;
import '../../models.dart';
import 'companion_attack_tile.dart';
import 'companion_fact.dart';

class CompanionFacts extends StatelessWidget {
  const CompanionFacts({super.key, required this.companion});

  final CharacterCompanion companion;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final p = companion;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 10),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            CompanionFact(
              label: l.companionAcShort,
              value: StatValue(
                statKey: 'companion.armorClass',
                text: '${p.armorClass}',
                title: l.companionAcOf(p.name),
                breakdown: p.breakdowns['armorClass'],
              ),
            ),
            CompanionFact(label: l.companionPassivePerception, text: '${p.passivePerception}'),
            if (p.breakdowns['saveDc'] case final dc?)
              CompanionFact(
                label: l.companionSaveDcShort,
                value: StatValue(
                  statKey: 'companion.saveDc',
                  text: '${dc.total}',
                  title: l.companionSaveDcOf(p.name),
                  breakdown: dc,
                ),
              ),
          ],
        ),
        if (p.savingThrows.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(l.companionSaves, style: theme.textTheme.labelLarge),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final e in p.savingThrows.entries)
                CompanionFact(
                  label: abilityLabel(l, e.key),
                  value: StatValue(
                    statKey: 'companion.save.${e.key}',
                    text: formatModifier(e.value),
                    title: l.companionSaveOf(abilityLabel(l, e.key)),
                    breakdown: p.breakdowns['save.${e.key}'],
                  ),
                ),
            ],
          ),
        ],
        if (p.skills.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(l.companionSkills, style: theme.textTheme.labelLarge),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final e in p.skills.entries)
                CompanionFact(
                  label: skillLabel(l, e.key),
                  value: StatValue(
                    statKey: 'companion.skill.${e.key}',
                    text: formatModifier(e.value),
                    title: skillLabel(l, e.key),
                    breakdown: p.breakdowns['skill.${e.key}'],
                  ),
                ),
            ],
          ),
        ],
        if (p.attacks.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l.companionActions, style: theme.textTheme.labelLarge),
          for (final (i, a) in p.attacks.indexed) CompanionAttackTile(attack: a, position: i),
        ],
        if (p.features.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(l.companionLevelFeatures, style: theme.textTheme.labelLarge),
          for (final f in p.features)
            Padding(
              key: Key('companion-feature-${f.level}'),
              padding: const EdgeInsets.only(top: 2),
              child: RichFactRow(
                l.companionLevelFeature(f.level),
                f.text,
                style: theme.textTheme.bodySmall,
              ),
            ),
        ],
      ],
    );
  }
}
