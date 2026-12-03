import 'dart:math';

import 'npc_name_table.dart';
import 'npc_name_tables_core.dart';
import 'npc_name_tables_more.dart';

class NpcNameGenerator {
  NpcNameGenerator([Random? random]) : _random = random ?? Random();

  final Random _random;

  String name(String raceIndex) {
    final table = _tables[raceIndex] ?? npcGenericNames;
    final first = _pick(table.starts) + _pick(table.middles) + _pick(table.ends);
    final given = _capitalize(first);
    if (table.families.isEmpty) return given;
    return '$given ${_pick(table.families)}';
  }

  T? pickOf<T>(List<T> options) => options.isEmpty ? null : _pick(options);

  T _pick<T>(List<T> list) => list[_random.nextInt(list.length)];

  static String _capitalize(String s) => s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}

const _tables = <String, NpcNameTable>{
  'human': npcHumanNames,
  'dwarf': npcDwarfNames,
  'elf': npcElfNames,
  'halfling': npcHalflingNames,
  'gnome': npcGnomeNames,
  'half-elf': npcHalfElfNames,
  'half-orc': npcHalfOrcNames,
  'dragonborn': npcDragonbornNames,
  'tiefling': npcTieflingNames,
};
