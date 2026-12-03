import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show NameWithOriginal, Paragraphs;
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/beast_models.dart';
import '../domain/catalog_format.dart';
import 'beast_labels.dart';
import '../../dice/d20_rolls.dart';

const _abilityOrder = ['str', 'dex', 'con', 'int', 'wis', 'cha'];

int _modifier(int score) => ((score - 10) / 2).floor();

class BeastAbilityRow extends StatelessWidget {
  const BeastAbilityRow({super.key, required this.abilities});

  final Map<String, int> abilities;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    return Row(
      key: const Key('beast-abilities'),
      children: [
        for (final a in _abilityOrder)
          Expanded(
            child: Column(
              children: [
                Text(abilityShortLabel(l, a), style: theme.textTheme.labelSmall),
                Text('${abilities[a] ?? 10}', style: theme.textTheme.titleMedium),
                Text(signedNumber(_modifier(abilities[a] ?? 10)), style: theme.textTheme.bodySmall),
              ],
            ),
          ),
      ],
    );
  }
}

class BeastActionCard extends StatelessWidget {
  const BeastActionCard({super.key, required this.action, required this.position});

  final BeastAction action;
  final int position;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bonus = action.attackBonus;
    final damage = action.damageExpression;
    final save = action.save;
    return Card(
      key: Key('beast-action-$position'),
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            NameWithOriginal(
              beastNameWithUsage(context.l5e, context.l10n, action.name, action.usage),
              original: action.originalName,
              style: theme.textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Paragraphs.text(action.description, style: theme.textTheme.bodySmall),
            if (bonus != null || damage != null || save != null) ...[
              const SizedBox(height: 6),
              BeastRollChips(
                name: action.name,
                attackBonus: bonus,
                damage: damage,
                damageTypes: action.damage.map((d) => d.type).whereType<String>().toList(),
                keyPrefix: 'beast',
                position: position,
                extra: [
                  if (save != null)
                    Chip(
                      key: Key('beast-save-$position'),
                      label: Text(
                        context.l5e.catalogBeastSaveDc(
                          save.dc,
                          abilityLabel(context.l5e, save.ability),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class BeastRollChips extends StatelessWidget {
  const BeastRollChips({
    super.key,
    required this.name,
    required this.attackBonus,
    required this.damage,
    this.damageTypes = const [],
    required this.keyPrefix,
    required this.position,
    this.extra = const [],
  });

  final String name;
  final int? attackBonus;
  final String? damage;
  final List<String> damageTypes;
  final String keyPrefix;
  final int position;
  final List<Widget> extra;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final bonus = attackBonus;
    final dice = damage;
    return Wrap(
      spacing: 8,
      runSpacing: 4,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        if (bonus != null)
          ActionChip(
            key: Key('$keyPrefix-attack-$position'),
            avatar: const AppIcon(AppIcons.dice, size: 18),
            label: Text(l.catalogBeastAttack(signedNumber(bonus))),
            onPressed: () => rollAndShow(
              context,
              '1d20${signedNumber(bonus)}',
              label: l.catalogBeastAttackRoll(name),
              rollContext: const RollContext(kind: Dnd5eRollKind.attack),
            ),
          ),
        if (dice != null)
          ActionChip(
            key: Key('$keyPrefix-damage-$position'),
            avatar: const AppIcon(AppIcons.dice, size: 18),
            label: Text(l.catalogBeastDamage(dice)),
            onPressed: () => rollAndShow(
              context,
              dice,
              label: [l.catalogBeastDamageRoll(name), ...damageTypes].join(' · '),
            ),
          ),
        ...extra,
      ],
    );
  }
}
