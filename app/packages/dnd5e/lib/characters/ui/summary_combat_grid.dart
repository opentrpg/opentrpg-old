import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_tiles.dart';

import '../../catalog/data/beast_json.dart' show withSpeedTags;
import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../models.dart';
import 'override_mark.dart';
import '../../ui/measure_format.dart';

class SummaryCombatGrid extends StatelessWidget {
  const SummaryCombatGrid({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final c = character;
    final sheet = c.sheet;
    return StatTileGrid(
      key: const Key('combat-grid'),
      children: [
        StatTile(
          statKey: 'armor-class',
          breakdownKey: 'armorClass',
          label: l.sheetSummaryArmorClass,
          value: '${sheet.armorClass}',
          breakdown: sheet.breakdown('armorClass'),
          mark: OverrideMark(character: c, field: 'armorClass'),
        ),
        StatTile(
          statKey: 'initiative',
          breakdownKey: 'initiative',
          label: l.sheetSummaryInitiative,
          value: formatModifier(sheet.initiative),
          breakdown: sheet.breakdown('initiative'),
          mark: OverrideMark(character: c, field: 'initiative'),
        ),
        StatTile(
          statKey: 'speed',
          breakdownKey: 'speed',
          totalText: formatFeet(sheet.speed),
          label: l.sheetSummarySpeed,
          value: formatFeet(sheet.speed),
          breakdown: sheet.breakdown('speed'),
          mark: OverrideMark(character: c, field: 'speed'),
        ),
        for (final mode in sheet.speeds.keys)
          StatTile(
            statKey: 'speed-$mode',
            breakdownKey: 'speed.$mode',
            totalText: formatFeet(sheet.speeds[mode]!),
            label: withSpeedTags(l, speedModeLabel(l, mode), sheet.speedTags[mode]),
            value: formatFeet(sheet.speeds[mode]!),
            breakdown: sheet.breakdown('speed.$mode'),
          ),
        StatTile(
          statKey: 'hp',
          breakdownKey: 'hitPointsMax',
          label: l.sheetSummaryMaxHp,
          value: '${sheet.hitPointsMax}',
          breakdown: sheet.breakdown('hitPointsMax'),
          mark: OverrideMark(character: c, field: 'hitPointsMax'),
        ),
        StatTile(
          statKey: 'passive-perception',
          breakdownKey: 'passivePerception',
          label: l.sheetSummaryPassivePerception,
          value: '${sheet.passivePerception}',
          breakdown: sheet.breakdown('passivePerception'),
          mark: OverrideMark(character: c, field: 'passivePerception'),
        ),
        StatTile(
          statKey: 'proficiency',
          breakdownKey: 'proficiencyBonus',
          label: l.sheetSummaryProficiency,
          value: formatModifier(sheet.proficiencyBonus),
          breakdown: sheet.breakdown('proficiencyBonus'),
          mark: OverrideMark(character: c, field: 'proficiencyBonus'),
        ),
        StatTile(
          statKey: 'hp-current',
          label: l.sheetSummaryCurrentHp,
          value: '${c.hitPointsCurrent} / ${sheet.hitPointsMax}',
        ),
        StatTile(statKey: 'temp-hp', label: l.sheetSummaryTempHp, value: '${c.temporaryHitPoints}'),
        StatTile(
          statKey: 'inspiration',
          label: l.sheetSummaryInspiration,
          value: c.inspirationMax > 1
              ? '${c.inspirationPoints} / ${c.inspirationMax}'
              : (c.inspiration ? l.sheetSummaryYes : l.sheetSummaryNo),
        ),
      ],
    );
  }
}
