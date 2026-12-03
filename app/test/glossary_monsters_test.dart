import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

import 'helpers/glossary_helpers.dart';

const _sameInSpanish = {
  'aboleth', 'ankheg', 'azer', 'balor', 'behir', 'berserker', 'bulette', 'chuul', 'couatl', //
  'deva', 'djinni', 'doppelganger', 'dretch', 'drider', 'drow', 'duergar', 'efreeti', //
  'ettercap', 'ettin', 'ghast', 'glabrezu', 'gnoll', 'goblin', 'grick', 'grimlock', 'hezrou', //
  'hobgoblin', 'kobold', 'kraken', 'lamia', 'magmin', 'marilith', 'medusa', 'merrow', //
  'nalfeshnee', 'noble', 'oni', 'otyugh', 'planetar', 'quasit', 'rakshasa', 'remorhaz', 'roc', //
  'sahuagin', 'solar', 'treant', 'triceratops', 'vrock', 'xorn',
};

void main() {
  final monsters = srdSeedFile('Monsters');

  test('every SRD monster has a Spanish name', () {
    final missing = [
      for (final m in monsters)
        if ((glossaryMonsters[m['index']] ?? '').trim().isEmpty) m['index'],
    ];
    expect(missing, isEmpty);
    expect(glossaryMonsters.length, monsters.length);
  });

  test('a Spanish name equal to the English one is a known shared name', () {
    final copied = [
      for (final m in monsters)
        if (glossaryMonsters[m['index']]!.toLowerCase() == (m['name'] as String).toLowerCase() &&
            !_sameInSpanish.contains(m['index']))
          m['index'],
    ];
    expect(copied, isEmpty);
  });

  test('no two monsters share a Spanish name', () {
    final names = glossaryMonsters.values.map(foldForSearch).toList();
    expect(names.toSet().length, names.length);
  });

  test('every SRD monster is found by its English name', () {
    for (final m in monsters) {
      expect(
        monsterTerm(name: m['name'] as String, language: 'es'),
        glossaryMonsters[m['index']],
        reason: m['name'] as String,
      );
    }
  });

  test('English, renamed and pack names keep their name', () {
    expect(monsterName('Skeleton', index: 'skeleton', language: 'en'), 'Skeleton');
    expect(monsterName('Skeleton', index: 'skeleton', language: 'es'), 'Esqueleto');
    expect(monsterName('Bonesy', language: 'es'), 'Bonesy');
    expect(monsterName('Skeleton', contentLanguage: 'es', language: 'es'), 'Skeleton');
  });
}
