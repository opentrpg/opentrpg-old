import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/encounter/domain/npc_names.dart';

void main() {
  test('con la misma semilla salen los mismos nombres', () {
    final a = NpcNameGenerator(Random(7));
    final b = NpcNameGenerator(Random(7));
    for (final race in ['human', 'dwarf', 'elf', 'tiefling', 'homebrew-x']) {
      expect(a.name(race), b.name(race));
    }
  });

  test('cada raza del SRD tiene su tabla y las demás usan la genérica', () {
    final names = NpcNameGenerator(Random(1));
    for (final race in [
      'human',
      'dwarf',
      'elf',
      'halfling',
      'gnome',
      'half-elf',
      'half-orc',
      'dragonborn',
      'tiefling',
      'una-raza-de-paquete',
    ]) {
      for (var i = 0; i < 20; i++) {
        final name = names.name(race);
        expect(name.trim(), isNotEmpty);
        expect(name[0], name[0].toUpperCase(), reason: name);
      }
    }
    // The dwarves carry a clan name; the generic ones do not.
    expect(names.name('dwarf'), contains(' '));
    expect(names.name('una-raza-de-paquete'), isNot(contains(' ')));
  });

  test('elige entre las opciones, y sin opciones no elige', () {
    final names = NpcNameGenerator(Random(3));
    expect(names.pickOf(const <String>[]), isNull);
    expect(['a', 'b'], contains(names.pickOf(['a', 'b'])));
  });
}
