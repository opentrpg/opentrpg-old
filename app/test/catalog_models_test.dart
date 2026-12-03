import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'catalog_fixtures.dart';

void main() {
  group('models', () {
    test('the subclass reads the features of levels[] with their level and sorted', () {
      final subclass = fighterDetailCatalog().subclasses.single;

      expect(subclass.name, 'Champion');
      expect(subclass.features.map((f) => f.name), ['Bonus Proficiency', 'Improved Critical']);
      expect(subclass.features.map((f) => f.level), [2, 3]);
      expect(subclass.features.last.description, [
        'Your weapon attacks score a critical hit on a 19 or 20.',
      ]);
    });
    test('the subclass gives the group level to a feature that has none', () {
      final subclass = Subclass.fromJson({
        'index': 's',
        'name': 'S',
        'levels': [
          {
            'level': 7,
            'features': [
              {'index': 'f', 'name': 'F'},
            ],
          },
        ],
      });

      expect(subclass.features.single.level, 7);
    });
    test('the subclass still accepts flat features', () {
      final subclass = Subclass.fromJson({
        'index': 's',
        'name': 'S',
        'features': [
          {'index': 'a', 'name': 'A', 'level': 6},
          {'index': 'b', 'name': 'B'},
        ],
      });

      expect(subclass.features.map((f) => f.index), ['b', 'a']);
      expect(subclass.features.map((f) => f.level), [0, 6]);
    });
    test('they tolerate missing or null fields', () {
      final spell = SpellDetail.fromJson({'index': 'x', 'name': null, 'level': null});
      expect(spell.level, 0);
      expect(spell.description, isEmpty);
      expect(spell.classes, isEmpty);

      final item = ItemDetail.fromJson({'id': 'i', 'name': 'Rope'});
      expect(item.damage, isNull);
      expect(item.armor, isNull);
      expect(item.cost, isNull);
    });
    test('the class resolves features by index and fills slots', () {
      final detail = ClassDetail.fromJson({
        'index': 'wizard',
        'name': 'Wizard',
        'hitDie': 6,
        'savingThrows': ['int', 'wis'],
        'features': [
          {
            'index': 'arcane-recovery',
            'name': 'Arcane Recovery',
            'level': 1,
            'description': ['x'],
          },
        ],
        'levels': [
          {
            'level': 1,
            'profBonus': 2,
            'featureIndexes': ['arcane-recovery'],
            'spellSlots': [2],
          },
        ],
      });
      expect(detail.levels.single.spellSlots, [2, 0, 0, 0, 0, 0, 0, 0, 0]);
      expect(detail.levels.single.features.single.description, ['x']);
      expect(detail.savingThrows, ['int', 'wis']);
    });
    test('the item reads nested damage, armor and range', () {
      final item = ItemDetail.fromJson({
        'id': 'i',
        'name': 'Chain Mail',
        'system': {
          'damage': {'dice': '1d4', 'type': 'piercing'},
          'armor': {'base': 16, 'addDex': false},
          'range': {'normal': 20, 'long': 60},
          'properties': [
            {'index': 'light', 'name': 'Light'},
            'Finesse',
          ],
        },
      });
      expect(item.damage?.type, 'piercing');
      expect(item.armor?.baseAc, 16);
      expect(item.rangeLong, 60);
      expect(item.properties, ['Light', 'Finesse']);
    });
    test('Page knows whether more elements remain', () {
      final page = Page<int>.fromJson({
        'items': [1, 2].map((i) => {'v': i}).toList(),
        'total': 5,
        'page': 1,
        'pageSize': 2,
      }, (json) => json['v'] as int);
      expect(page.items, [1, 2]);
      expect(page.hasMore, isTrue);
    });

    test('detail models read the provenance of the element', () {
      final spell = SpellDetail.fromJson({
        'index': 'origen-chispa',
        'name': 'Chispa',
        'level': 0,
        'provenance': {'book': 'Crónicas del Faro', 'edition': '2', 'page': 'iv'},
      });
      expect(spell.provenance?.label((page) => 'p. $page'), 'Crónicas del Faro · 2 · p. iv');

      final condition = Condition.fromJson({
        'index': 'blinded',
        'name': 'Blinded',
        'provenance': {'book': 'System Reference Document 5.1', 'edition': null, 'page': null},
      });
      expect(condition.provenance?.label((page) => 'p. $page'), 'System Reference Document 5.1');
      expect(Condition.fromJson({'index': 'x', 'provenance': null}).provenance, isNull);
      expect(
        Condition.fromJson({
          'index': 'x',
          'provenance': {'book': ' '},
        }).provenance,
        isNull,
      );
    });
  });
}
