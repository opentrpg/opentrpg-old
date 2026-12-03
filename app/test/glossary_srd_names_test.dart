import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

import 'helpers/glossary_helpers.dart';

void main() {
  test('the SRD backgrounds and level choice names, in Spanish', () {
    expectCovered(GlossaryGroup.backgrounds, srdIndexes('Backgrounds'));
    final rules = jsonDecode(File('${srdSeed().path}/level-choices.json').readAsStringSync());
    final names = {
      for (final r in (rules['rules'] as List).cast<Map<String, dynamic>>())
        (r['name'] as String).replaceAll(RegExp(r' \(.*\)$'), ''),
    };
    final missing = [
      for (final n in names)
        if (featureTerm(n, language: 'es') == null) n,
    ];
    expect(missing, isEmpty);
    expect(featureName('Arcane Tradition', language: 'es'), 'Tradición arcana');
    expect(
      localizedTerm(GlossaryGroup.backgrounds, 'Acolyte', index: 'acolyte', language: 'es'),
      'Acólito',
    );
  });

  test('the SRD hit point modes, in Spanish', () {
    final pack = jsonDecode(File('${srdSeed().parent.path}/srd-5.1.pack.json').readAsStringSync());
    expectCovered(GlossaryGroup.hitPointModes, [
      for (final m in (pack['hitPointModes'] as List).cast<Map<String, dynamic>>())
        m['index'] as String,
    ]);
  });

  test('the SRD pack names its races and subraces as the glossary does', () {
    final pack = jsonDecode(File('${srdSeed().parent.path}/srd-5.1.pack.json').readAsStringSync());
    String? spanish(Map<String, dynamic> e) => (e['localized'] as Map?)?['es']?['name'] as String?;
    for (final race in (pack['races'] as List).cast<Map<String, dynamic>>()) {
      expect(
        spanish(race),
        glossaryOf(GlossaryGroup.races)[race['index']],
        reason: race['index'] as String,
      );
      for (final sub in (race['subraces'] as List? ?? const []).cast<Map<String, dynamic>>()) {
        expect(
          spanish(sub),
          glossaryOf(GlossaryGroup.subraces)[sub['index']],
          reason: sub['index'] as String,
        );
      }
    }
  });

  test('the SRD creature damage defenses, in Spanish', () {
    final defenses = {
      for (final m in srdSeedFile('Monsters'))
        for (final key in const [
          'damage_resistances',
          'damage_immunities',
          'damage_vulnerabilities',
        ])
          ...(m[key] as List? ?? const []).cast<String>(),
    };
    final missing = [
      for (final d in defenses)
        if (damageDefenseLabel(d, language: 'es') == d) d,
    ];
    expect(missing, isEmpty);
    expect(damageDefenseLabel('bludgeoning', language: 'es'), 'contundente');
  });
}
