import 'dart:math';

import '../../catalog/data/npc_name_models.dart';

class NpcNameGenerator {
  NpcNameGenerator(this.tables, [Random? random]) : _random = random ?? Random();

  final List<NpcNameTable> tables;
  final Random _random;

  bool covers(String raceIndex) => _tableFor(raceIndex) != null;

  String name(String raceIndex) {
    final table = _tableFor(raceIndex) ?? (throw StateError('no name table for $raceIndex'));
    final first = _pick(table.starts) + _pick(table.middles) + _pick(table.ends);
    final given = _capitalize(first);
    if (table.families.isEmpty) return given;
    return '$given ${_pick(table.families)}';
  }

  T? pickOf<T>(List<T> options) => options.isEmpty ? null : _pick(options);

  NpcNameTable? _tableFor(String raceIndex) {
    for (final t in tables) {
      if (t.races.contains(raceIndex)) return t;
    }
    for (final t in tables) {
      if (t.isGeneric) return t;
    }
    return null;
  }

  T _pick<T>(List<T> list) => list[_random.nextInt(list.length)];

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
