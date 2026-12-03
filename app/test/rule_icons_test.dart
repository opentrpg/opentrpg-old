import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_dnd5e/characters/models.dart' show abilityKeys;
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_frame.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';
import 'package:opentrpg_dnd5e/i18n/glossary_es/rules.dart';
import 'package:opentrpg_dnd5e/i18n/glossary_es/world.dart';
import 'package:opentrpg_dnd5e/ui/rule_icons.dart';

void main() {
  test('every SRD condition, damage type, school and ability has its own icon', () {
    for (final key in glossaryConditions.keys) {
      expect(conditionIcon(key), isNotNull, reason: key);
    }
    for (final key in glossaryDamageTypes.keys) {
      expect(damageTypeIcon(key), isNotNull, reason: key);
    }
    for (final key in glossaryMagicSchools.keys) {
      expect(schoolIcon(key), isNotNull, reason: key);
    }
    for (final key in abilityKeys) {
      expect(abilityIcon(key), isNotNull, reason: key);
    }
    final icons = [
      ...damageTypeIcons.values,
      ...schoolIcons.values,
      ...abilityIcons.values,
      ...conditionIcons.values,
    ];
    expect(icons.toSet().length, icons.length);
  });

  test('lookups ignore case and take the first of combined damage types', () {
    expect(damageTypeIcon('Slashing'), AppIcons.damageSlashing);
    expect(damageTypeIcon('fire + cold'), AppIcons.damageFire);
    expect(schoolIcon('Evocation'), AppIcons.schoolEvocation);
    expect(abilityIcon('strength'), AppIcons.abilityStrength);
    expect(conditionIcon('homebrew-curse'), isNull);
  });

  test('a class panel row without its own icon takes the icon of its block', () {
    const header = RowHeader(id: 'r', feature: 'f');
    const few = PanelUses(max: 3, used: 0);
    const many = PanelUses(max: 20, used: 0);
    expect(blockIconOf(const CounterRow(header, uses: few)), AppIcons.blockUses);
    expect(blockIconOf(const CounterRow(header, uses: many)), AppIcons.blockCounter);
    expect(
      blockIconOf(const PoolRow(header, uses: many, spend: SliderSpend(), targets: [])),
      AppIcons.blockAmountPool,
    );
    expect(blockIconOf(const DieRow(header, die: 'd8', crit: false)), AppIcons.blockDicePool);
    expect(blockIconOf(const NoteRow(header, text: 'x')), isNull);
  });
}
