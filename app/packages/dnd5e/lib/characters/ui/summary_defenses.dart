import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../l10n/dnd5e_l10n.dart';
import '../../catalog/domain/catalog_format.dart';
import '../domain/character_format.dart';
import '../models.dart';
import '../../ui/rule_icon_widgets.dart';

bool hasDefenses(CharacterSheet sheet) =>
    sheet.resistances.isNotEmpty ||
    sheet.immunities.isNotEmpty ||
    sheet.conditionImmunities.isNotEmpty ||
    sheet.lostSavingThrows.isNotEmpty ||
    sheet.lostSkills.isNotEmpty;

class DefensesSection extends StatelessWidget {
  const DefensesSection({super.key, required this.sheet});

  final CharacterSheet sheet;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    Widget chip(String key, String text, String label, [Widget? avatar]) => Tooltip(
      message: label,
      child: Chip(
        key: Key(key),
        avatar: avatar,
        label: Text(label.isEmpty ? text : '$text · $label'),
      ),
    );

    Widget group(String title, String key, List<Widget> chips) => Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.labelLarge),
          Wrap(key: Key(key), spacing: 8, runSpacing: 4, children: chips),
        ],
      ),
    );

    return Column(
      key: const Key('defenses'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l.sheetDefensesTitle),
        if (sheet.resistances.isNotEmpty)
          group(l.sheetDefensesResistances, 'resistances', [
            for (final r in sheet.resistances)
              chip(
                'resistance-${r.damageType}',
                damageTypeLabel(r.damageType),
                r.label,
                damageTypeGlyph(r.damageType),
              ),
          ]),
        if (sheet.immunities.isNotEmpty)
          group(l.sheetDefensesImmunities, 'immunities', [
            for (final i in sheet.immunities)
              chip('immunity-${i.type}', damageTypeLabel(i.type), i.label, damageTypeGlyph(i.type)),
          ]),
        if (sheet.conditionImmunities.isNotEmpty)
          group(l.sheetDefensesConditions, 'condition-immunities', [
            for (final i in sheet.conditionImmunities)
              chip(
                'condition-immunity-${i.type}',
                conditionLabel(i.type),
                i.label,
                conditionGlyph(i.type),
              ),
          ]),
        if (sheet.lostSavingThrows.isNotEmpty)
          group(l.sheetDefensesLostSaves, 'lost-saves', [
            for (final lost in sheet.lostSavingThrows)
              chip('lost-save-${lost.type}', abilityLabel(l, lost.type), lost.label),
          ]),
        if (sheet.lostSkills.isNotEmpty)
          group(l.sheetDefensesLostSkills, 'lost-skills', [
            for (final lost in sheet.lostSkills)
              chip('lost-skill-${lost.type}', skillLabel(l, lost.type), lost.label),
          ]),
      ],
    );
  }
}
