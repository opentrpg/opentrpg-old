import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../../catalog/domain/catalog_format.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'override_mark.dart';
import 'sheet_tab_support.dart';
import '../../dice/d20_rolls.dart';
import '../../ui/rule_icons.dart';

class SavingThrowRow extends StatelessWidget {
  const SavingThrowRow({super.key, required this.character, required this.abilityKey});

  final CharacterDetail character;
  final String abilityKey;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final save = character.sheet.savingThrows[abilityKey];
    final proficient = save?.proficient ?? false;
    final rollLabel = l.sheetSaveRoll(abilityLabel(l, abilityKey));
    return ListTile(
      key: Key('save-$abilityKey'),
      dense: true,
      contentPadding: EdgeInsets.zero,
      onTap: () => rollAndShow(context, d20Expression(save?.value ?? 0), label: rollLabel),
      leading: Icon(
        proficient ? Icons.circle : Icons.radio_button_unchecked,
        key: Key(proficient ? 'save-proficient-$abilityKey' : 'save-plain-$abilityKey'),
        size: 18,
        semanticLabel: proficient ? l.sheetProficient : l.sheetNotProficient,
      ),
      title: Row(
        children: [
          AppIcon(abilityIcon(abilityKey) ?? AppIcons.dice, size: 18),
          const SizedBox(width: 6),
          Flexible(child: Text(abilityLabel(l, abilityKey))),
        ],
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const AppIcon(AppIcons.dice, size: 16),
          const SizedBox(width: 8),
          StatValue(
            statKey: 'save.$abilityKey',
            title: rollLabel,
            text: formatModifier(save?.value ?? 0),
            breakdown: character.sheet.breakdown('save.$abilityKey'),
            style: sheetNumeric(Theme.of(context).textTheme.bodyLarge),
          ),
          OverrideMark(character: character, field: 'save.$abilityKey'),
        ],
      ),
    );
  }
}
