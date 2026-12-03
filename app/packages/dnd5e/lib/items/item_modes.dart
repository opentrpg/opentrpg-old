import 'package:opentrpg_core/features/items/data/models.dart';

import '../catalog/data/json_readers.dart';
import 'dnd5e_item.dart';

enum SwitchCost { none, objectInteraction, bonusAction, action, custom }

SwitchCost? switchCostFromJson(Object? value) => switch (value) {
  'None' => SwitchCost.none,
  'ObjectInteraction' => SwitchCost.objectInteraction,
  'BonusAction' => SwitchCost.bonusAction,
  'Action' => SwitchCost.action,
  'Custom' => SwitchCost.custom,
  _ => null,
};

class ItemModeRef {
  const ItemModeRef({required this.key, required this.name, this.originalName});

  static ItemModeRef? maybeFromJson(Object? json) {
    final map = jsonMap(json);
    final key = jsonStrOrNull(map?['key']);
    if (key == null) return null;
    return ItemModeRef(
      key: key,
      name: jsonStr(map?['name'], key),
      originalName: jsonStrOrNull(map?['originalName']),
    );
  }

  static List<ItemModeRef> listFromJson(Object? json) => [
    if (json is List)
      for (final entry in json) ?maybeFromJson(entry),
  ];

  final String key;
  final String name;
  final String? originalName;
}

class ItemModeOption {
  const ItemModeOption({
    required this.key,
    required this.name,
    required this.weapon,
    this.requires = const {},
    this.originalName,
  });

  static ItemModeOption? maybeFromJson(Object? json) {
    final map = jsonMap(json);
    final key = jsonStrOrNull(map?['key']);
    final weapon = jsonMap(map?['weapon']);
    if (key == null || weapon == null) return null;
    final requires = jsonMap(weapon['requires']) ?? const {};
    return ItemModeOption(
      key: key,
      name: jsonStr(map?['name'], key),
      weapon: Dnd5eItem.fromJson(weapon),
      requires: {for (final e in requires.entries) e.key: ?jsonInt(e.value)},
      originalName: jsonStrOrNull(map?['originalName']),
    );
  }

  final String key;
  final String name;
  final Dnd5eItem weapon;
  final Map<String, int> requires;
  final String? originalName;
}

class ItemModeSet {
  const ItemModeSet({
    required this.modes,
    required this.defaultMode,
    this.switchCost = SwitchCost.none,
    this.switchText,
  });

  static ItemModeSet? maybeFromJson(Map<String, dynamic> system) {
    final raw = system['modes'];
    final modes = [
      if (raw is List)
        for (final entry in raw) ?ItemModeOption.maybeFromJson(entry),
    ];
    if (modes.isEmpty) return null;
    return ItemModeSet(
      modes: modes,
      defaultMode: jsonStr(system['defaultMode'], modes.first.key),
      switchCost: switchCostFromJson(system['switchCost']) ?? SwitchCost.none,
      switchText: jsonStrOrNull(system['switchText']),
    );
  }

  final List<ItemModeOption> modes;
  final String defaultMode;
  final SwitchCost switchCost;
  final String? switchText;

  ItemModeOption active(String? key) =>
      modes.where((m) => m.key == key).firstOrNull ??
      modes.where((m) => m.key == defaultMode).firstOrNull ??
      modes.first;
}

ItemModeOption? activeModeOfEntry(CharacterItem item) {
  final set = ItemModeSet.maybeFromJson(item.effective.system);
  if (set == null) return null;
  return set.active(
    jsonStrOrNull(item.system['activeMode']) ?? jsonStrOrNull(item.effective.system['activeMode']),
  );
}
