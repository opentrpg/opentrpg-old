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
  double? weight,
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
  weight: weight,
  system: {
    'effects': ?effects,
    'rarity': ?rarity,
    'requiresAttunement': ?requiresAttunement,
    if (damageDice != null || damageType != null || versatileDice != null)
      'damage': {'dice': ?damageDice, 'type': ?damageType, 'versatile': ?versatileDice},
    'properties': ?properties,
    if (rangeNormal != null || rangeLong != null)
      'range': {'normal': ?rangeNormal, 'long': ?rangeLong},
    if (armorClassBase != null ||
        addDexModifier != null ||
        maxDexBonus != null ||
        strengthMinimum != null ||
        stealthDisadvantage != null)
      'armor': {
        'base': ?armorClassBase,
        'addDex': ?addDexModifier,
        'maxDex': ?maxDexBonus,
        'strengthMinimum': ?strengthMinimum,
        'stealthDisadvantage': ?stealthDisadvantage,
      },
    'attackBonus': ?attackBonus,
    'damageBonus': ?damageBonus,
    if (modifiers != null) 'modifiers': [for (final m in modifiers) m.toJson()],
  },
);

extension Dnd5eItemOverrides on ItemOverrides {
  Map<String, dynamic>? get _damage => jsonMap(system['damage']);
  Map<String, dynamic>? get _range => jsonMap(system['range']);
  Map<String, dynamic>? get _armor => jsonMap(system['armor']);

  String? get damageDice => jsonStrOrNull(_damage?['dice']);
  String? get damageType => jsonStrOrNull(_damage?['type']);
  String? get versatileDice => jsonStrOrNull(_damage?['versatile']);
  List<String>? get properties => jsonStrListOrNull(system['properties']);
  int? get rangeNormal => jsonInt(_range?['normal']);
  int? get rangeLong => jsonInt(_range?['long']);
  int? get armorClassBase => jsonInt(_armor?['base']);
  bool? get addDexModifier => jsonBoolOrNull(_armor?['addDex']);
  int? get maxDexBonus => jsonInt(_armor?['maxDex']);
  int? get strengthMinimum => jsonInt(_armor?['strengthMinimum']);
  bool? get stealthDisadvantage => jsonBoolOrNull(_armor?['stealthDisadvantage']);
  String? get rarity => jsonStrOrNull(system['rarity']);
  bool? get requiresAttunement => jsonBoolOrNull(system['requiresAttunement']);
  int? get attackBonus => jsonInt(system['attackBonus']);
  int? get damageBonus => jsonInt(system['damageBonus']);
  List<String>? get effects => jsonStrListOrNull(system['effects']);

  List<ItemModifier>? get modifiers =>
      system['modifiers'] is List ? ItemModifier.listFromJson(system['modifiers']) : null;
}
