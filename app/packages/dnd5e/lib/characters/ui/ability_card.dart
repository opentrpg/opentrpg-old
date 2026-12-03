import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_core/core/theme/icon_label.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../../catalog/domain/catalog_format.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'override_mark.dart';
import 'sheet_tab_support.dart';
import '../../dice/d20_rolls.dart';
import '../../ui/rule_icons.dart';

class AbilityCard extends StatelessWidget {
  const AbilityCard({super.key, required this.character, required this.abilityKey});

  final CharacterDetail character;
  final String abilityKey;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final ability = character.sheet.ability(abilityKey);
    return StyledCard(
      key: Key('ability-$abilityKey'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(8),
      onTap: () => rollAndShow(
        context,
        d20Expression(ability.modifier),
        label: l.sheetAbilityCheck(abilityLabel(l, abilityKey)),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconLabel(
              abilityIcon(abilityKey) ?? AppIcons.dice,
              abilityLabel(l, abilityKey),
              key: Key('ability-label-$abilityKey'),
              size: 14,
              style: theme.textTheme.labelMedium,
            ),
            Text(
              formatModifier(ability.modifier),
              style: sheetNumeric(theme.textTheme.headlineSmall),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                StatValue(
                  statKey: 'ability.$abilityKey',
                  title: abilityLabel(l, abilityKey),
                  text: '${ability.score}',
                  breakdown: character.sheet.breakdown('ability.$abilityKey'),
                  style: sheetNumeric(theme.textTheme.bodyMedium),
                ),
                OverrideMark(character: character, field: 'ability.$abilityKey'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
