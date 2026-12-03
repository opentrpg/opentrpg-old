import 'package:opentrpg_core/features/items/data/models.dart';

import '../catalog/data/json_readers.dart';
import '../catalog/data/models.dart' show ItemModifier;

ItemOverrides dnd5eItemOverrides({
  String? name,
  List<String>? description,
  String? category,
  String? damageDice,
  String? damageType,
  String? versatileDice,
  List<String>? properties,
  int? rangeNormal,
  int? rangeLong,
  int? armorClassBase,
  bool? addDexModifier,
  int? maxDexBonus,
  int? strengthMinimum,
  bool? stealthDisadvantage,
  double? weightLb,
  String? rarity,
  bool? requiresAttunement,
  int? attackBonus,
  int? damageBonus,
  List<String>? effects,
  List<ItemModifier>? modifiers,
}) => ItemOverrides(
  name: name,
  description: description,
  category: category,
  weight: weightLb,
  system: {
    'effects': ?effects,
    'damageDice': ?damageDice,
    'damageType': ?damageType,
    'versatileDice': ?versatileDice,
    'properties': ?properties,
    'rangeNormal': ?rangeNormal,
    'rangeLong': ?rangeLong,
    'armorClassBase': ?armorClassBase,
    'addDexModifier': ?addDexModifier,
    'maxDexBonus': ?maxDexBonus,
    'strengthMinimum': ?strengthMinimum,
    'stealthDisadvantage': ?stealthDisadvantage,
    'rarity': ?rarity,
    'requiresAttunement': ?requiresAttunement,
    'attackBonus': ?attackBonus,
    'damageBonus': ?damageBonus,
    if (modifiers != null) 'modifiers': [for (final m in modifiers) m.toJson()],
  },
);

extension Dnd5eItemOverrides on ItemOverrides {
  String? get damageDice => jsonStrOrNull(system['damageDice']);
  String? get damageType => jsonStrOrNull(system['damageType']);
  String? get versatileDice => jsonStrOrNull(system['versatileDice']);
  List<String>? get properties => jsonStrListOrNull(system['properties']);
  int? get rangeNormal => jsonInt(system['rangeNormal']);
  int? get rangeLong => jsonInt(system['rangeLong']);
  int? get armorClassBase => jsonInt(system['armorClassBase']);
  bool? get addDexModifier => jsonBoolOrNull(system['addDexModifier']);
  int? get maxDexBonus => jsonInt(system['maxDexBonus']);
  int? get strengthMinimum => jsonInt(system['strengthMinimum']);
  bool? get stealthDisadvantage => jsonBoolOrNull(system['stealthDisadvantage']);
  String? get rarity => jsonStrOrNull(system['rarity']);
  bool? get requiresAttunement => jsonBoolOrNull(system['requiresAttunement']);
  int? get attackBonus => jsonInt(system['attackBonus']);
  int? get damageBonus => jsonInt(system['damageBonus']);
  List<String>? get effects => jsonStrListOrNull(system['effects']);

  List<ItemModifier>? get modifiers =>
      system['modifiers'] is List ? ItemModifier.listFromJson(system['modifiers']) : null;
}
