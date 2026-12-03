import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';
import '../../dice/d20_rolls.dart';

Future<AdvantageMode?> pickAdvantageMode(BuildContext context, String title) {
  return showModalBottomSheet<AdvantageMode>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(title)),
          ListTile(
            key: const Key('mode-normal'),
            leading: const AppIcon(AppIcons.dice),
            title: Text(context.l5e.skillRollsNormal),
            onTap: () => Navigator.of(sheetContext).pop(AdvantageMode.normal),
          ),
          ListTile(
            key: const Key('mode-advantage'),
            leading: const Icon(Icons.arrow_upward),
            title: Text(context.l5e.skillRollsAdvantage),
            onTap: () => Navigator.of(sheetContext).pop(AdvantageMode.advantage),
          ),
          ListTile(
            key: const Key('mode-disadvantage'),
            leading: const Icon(Icons.arrow_downward),
            title: Text(context.l5e.skillRollsDisadvantage),
            onTap: () => Navigator.of(sheetContext).pop(AdvantageMode.disadvantage),
          ),
        ],
      ),
    ),
  );
}

Future<void> rollSkill(
  BuildContext context,
  SheetSkill skill, [
  AdvantageMode mode = AdvantageMode.normal,
]) => rollAndShow(
  context,
  d20Expression(skill.value, mode: mode),
  label: skillLabel(context.l5e, skill.index, skill.name),
);

Future<void> rollSkillWithMode(BuildContext context, SheetSkill skill) async {
  final mode = await pickAdvantageMode(context, skillLabel(context.l5e, skill.index, skill.name));
  if (mode == null || !context.mounted) return;
  await rollSkill(context, skill, mode);
}
