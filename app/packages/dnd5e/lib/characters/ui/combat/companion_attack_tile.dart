import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';

import '../../../catalog/domain/catalog_format.dart' show abilityLabel;
import '../../../catalog/ui/beast_labels.dart' show beastNameWithUsage;
import '../../../catalog/ui/beast_page.dart' show BeastRollChips;
import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/character_format.dart' show formatModifier;
import '../../models.dart';
import 'combat_rows.dart' show ClampedDescription;

class CompanionAttackTile extends StatelessWidget {
  const CompanionAttackTile({super.key, required this.attack, required this.position});

  final CompanionAttack attack;
  final int position;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final a = attack;
    return Padding(
      key: Key('companion-action-$position'),
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  beastNameWithUsage(l, context.l10n, a.name, a.usage),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (a.attackBonus != null)
                StatValue(
                  statKey: 'companion.attack.$position',
                  text: formatModifier(a.attackBonus!),
                  title: l.companionAttackOf(a.name),
                  breakdown: a.attackBreakdown,
                ),
              if (a.damageBreakdown != null) ...[
                const SizedBox(width: 8),
                StatValue(
                  statKey: 'companion.damage.$position',
                  text: l.companionDamageText(formatModifier(a.damageBreakdown!.total)),
                  title: l.companionDamageBonusOf(a.name),
                  breakdown: a.damageBreakdown,
                  totalText: formatModifier(a.damageBreakdown!.total),
                ),
              ],
            ],
          ),
          if (a.save case final save?)
            Text(
              l.companionAttackSave(save.dc, abilityLabel(l, save.ability.toLowerCase())),
              key: Key('companion-action-save-$position'),
              style: theme.textTheme.bodySmall,
            ),
          if (a.attackBonus == null && a.description.isNotEmpty)
            ClampedDescription(a.description, title: a.name),
          if (a.attackBonus != null || a.damageExpression != null)
            BeastRollChips(
              name: a.name,
              attackBonus: a.attackBonus,
              damage: a.damageExpression,
              damageTypes: a.damage.map((d) => d.type).whereType<String>().toList(),
              keyPrefix: 'companion',
              position: position,
            ),
        ],
      ),
    );
  }
}
