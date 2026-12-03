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
}
