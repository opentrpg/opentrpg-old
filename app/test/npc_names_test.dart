import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/npc_name_models.dart';
import 'package:opentrpg_dnd5e/encounter/domain/npc_names.dart';

const _dwarf = NpcNameTable(
  index: 'pack-dwarves',
  races: ['dwarf'],
  starts: ['bar', 'dur'],
  middles: ['', 'in'],
  ends: ['ak', 'or'],
  families: ['Stonelight'],
);

const _generic = NpcNameTable(index: 'pack-generic', starts: ['al'], ends: ['an']);

void main() {
  test('the same seed gives the same names', () {
    final a = NpcNameGenerator(const [_dwarf, _generic], Random(7));
    final b = NpcNameGenerator(const [_dwarf, _generic], Random(7));
    for (final race in ['dwarf', 'elf', 'homebrew-x']) {
      expect(a.name(race), b.name(race));
    }
  });

  test('names are built from the server table of the race, the generic one otherwise', () {
    final names = NpcNameGenerator(const [_dwarf, _generic], Random(1));
    final pattern = RegExp(r'^(Bar|Dur)(in)?(ak|or) Stonelight$');
    for (var i = 0; i < 30; i++) {
      expect(names.name('dwarf'), matches(pattern));
    }
    expect(names.name('elf'), 'Alan');
  });

  test('without its own or a generic table a race is not covered', () {
    final names = NpcNameGenerator(const [_dwarf], Random(2));
    expect(names.covers('dwarf'), isTrue);
    expect(names.covers('elf'), isFalse);
    expect(() => names.name('elf'), throwsStateError);
  });

  test('a table parses from the server shape, with optional lists missing', () {
    final table = NpcNameTable.fromJson({
      'index': 'pack-x',
      'races': null,
      'starts': ['a'],
      'middles': null,
      'ends': ['b'],
      'families': null,
      'source': 'pack',
    });
    expect(table.index, 'pack-x');
    expect(table.isGeneric, isTrue);
    expect(table.middles, ['']);
    expect(table.families, isEmpty);
    expect(NpcNameGenerator([table]).name('human'), 'Ab');
  });

  test('it picks among the options, and with none it picks nothing', () {
    final names = NpcNameGenerator(const [_generic], Random(3));
    expect(names.pickOf(const <String>[]), isNull);
    expect(['a', 'b'], contains(names.pickOf(['a', 'b'])));
  });
}
