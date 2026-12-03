import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_value.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart';
import '../domain/class_theme.dart' show classLabelOf;
import '../models.dart';
import 'override_mark.dart';
import 'sheet_tab_support.dart';

String spellSourceLabel(Dnd5eLocalizations l, CharacterDetail character, String classIndex) {
  if (classIndex == raceSpellClassIndex) return l.sheetSpellsRace;
  for (final c in character.classes) {
    if (c.classIndex == classIndex) return c.localizedName;
  }
  for (final s in character.sheet.spellcasting) {
    if (s.classIndex == classIndex && s.name != null) return s.name!;
  }
  return classLabelOf(classIndex, titleFromSpellIndex(classIndex));
}

class SpellcastingRow extends StatelessWidget {
  const SpellcastingRow({super.key, required this.character, required this.spellcasting});

  final CharacterDetail character;
  final Spellcasting spellcasting;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final sc = spellcasting;
    final className = sc.name ?? spellSourceLabel(l, character, sc.classIndex);
    final sheet = character.sheet;
    final style = Theme.of(context).textTheme.bodyMedium;
    final bold = style?.copyWith(fontWeight: FontWeight.w600);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          Text('$className: ', style: bold),
          Text('${l.sheetSpellcastingDc} ', style: style),
          StatValue(
            statKey: 'spellSaveDc.${sc.classIndex}',
            title: l.sheetSpellcastingDcTitle(className),
            text: '${sc.saveDc}',
            breakdown: sheet.breakdown('spellSaveDc.${sc.classIndex}'),
            style: style,
          ),
          Text(' · ${l.sheetSpellcastingAttack} ', style: style),
          StatValue(
            statKey: 'spellAttackBonus.${sc.classIndex}',
            title: l.sheetSpellcastingAttackTitle(className),
            text: formatModifier(sc.attackBonus),
            breakdown: sheet.breakdown('spellAttackBonus.${sc.classIndex}'),
            style: style,
          ),
          if (sc.cantripSaveDc != null) ...[
            Text(' · ${l.sheetSpellcastingCantripDc} ', style: style),
            StatValue(
              statKey: 'spellSaveDc.${sc.classIndex}.cantrip',
              textKey: Key('sheet-cantrip-dc-${sc.classIndex}'),
              title: l.sheetSpellcastingCantripDcTitle(className),
              text: '${sc.cantripSaveDc}',
              breakdown: sheet.breakdown('spellSaveDc.${sc.classIndex}.cantrip'),
              style: style,
            ),
          ],
          if (sc.cantripAttackBonus != null) ...[
            Text(' · ${l.sheetSpellcastingCantripAttack} ', style: style),
            StatValue(
              statKey: 'spellAttackBonus.${sc.classIndex}.cantrip',
              textKey: Key('sheet-cantrip-attack-${sc.classIndex}'),
              title: l.sheetSpellcastingCantripAttackTitle(className),
              text: formatModifier(sc.cantripAttackBonus!),
              breakdown: sheet.breakdown('spellAttackBonus.${sc.classIndex}.cantrip'),
              style: style,
            ),
          ],
          if (sc.abilityOverridden) ...[
            Text(
              ' · ${abilityName(l, sc.ability)}',
              key: Key('sheet-spell-ability-${sc.classIndex}'),
              style: style,
            ),
            OverrideMark(character: character, field: 'spellcastingAbility.${sc.classIndex}'),
          ],
          if (sc.criticalRange < 20)
            Text(
              ' · ${l.sheetSpellcastingCrit(sc.criticalRange)}',
              key: Key('sheet-spell-crit-${sc.classIndex}'),
              style: style,
            ),
          if (sc.saveAutoFail case final autoFail?)
            Text(
              ' · ${l.sheetSpellcastingSaveAutoFail(autoFail)}',
              key: Key('sheet-spell-autofail-${sc.classIndex}'),
              style: style,
            ),
          if (sc.preparedMax != null)
            Text(' · ${l.sheetSpellcastingPrepared(sc.preparedMax!)}', style: style),
          if (sc.spellsKnownMax != null)
            Text(
              ' · ${l.sheetSpellcastingKnown(sc.spellsKnownMax!)}',
              key: Key('sheet-spells-known-max-${sc.classIndex}'),
              style: style,
            ),
          if (sc.cantripsKnownMax != null)
            Text(
              ' · ${l.sheetSpellcastingCantrips(sc.cantripsKnownMax!)}',
              key: Key('sheet-cantrips-known-max-${sc.classIndex}'),
              style: style,
            ),
        ],
      ),
    );
  }
}
