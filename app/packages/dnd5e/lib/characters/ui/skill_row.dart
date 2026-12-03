import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'override_mark.dart';
import 'sheet_tab_support.dart';
import 'skill_rolls.dart' show rollSkill, rollSkillWithMode;

class SkillRow extends StatelessWidget {
  const SkillRow({super.key, required this.character, required this.skill});

  final CharacterDetail character;
  final SheetSkill skill;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final status = skill.expertise
        ? l.sheetExpertise
        : skill.proficient
        ? l.sheetProficient
        : null;
    return ListTile(
      key: Key('skill-${skill.index}'),
      dense: true,
      contentPadding: EdgeInsets.zero,
      onTap: () => rollSkill(context, skill),
      onLongPress: () => rollSkillWithMode(context, skill),
      leading: Icon(
        skill.expertise
            ? Icons.stars
            : skill.proficient
            ? Icons.circle
            : Icons.radio_button_unchecked,
        size: 18,
        semanticLabel: status ?? l.sheetNotProficient,
      ),
      title: Text(skillLabel(l, skill.index, skill.name)),
      subtitle: status == null ? null : Text(status),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          StatValue(
            statKey: 'skill.${skill.index}',
            title: skillLabel(l, skill.index, skill.name),
            text: formatModifier(skill.value),
            breakdown: character.sheet.breakdown('skill.${skill.index}'),
            style: sheetNumeric(Theme.of(context).textTheme.titleMedium),
          ),
          OverrideMark(character: character, field: 'skill.${skill.index}'),
        ],
      ),
    );
  }
}
