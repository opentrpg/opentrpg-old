import 'json_support.dart';

class Spellcasting {
  const Spellcasting({
    required this.classIndex,
    required this.ability,
    required this.saveDc,
    required this.attackBonus,
    this.preparedMax,
    this.spellsKnownMax,
    this.cantripsKnownMax,
    this.maxSpellLevel = 0,
    this.progression,
    this.hitPointCost = const [],
    this.usesResource,
    this.cantripSaveDc,
    this.cantripAttackBonus,
    this.criticalRange = 20,
    this.criticalRangeSource,
    this.saveAutoFail,
    this.name,
    this.abilityOverridden = false,
  });
  factory Spellcasting.fromJson(Map<String, dynamic> json) => Spellcasting(
    classIndex: jsonStr(json['classIndex']),
    name: jsonStrOrNull(json['name']),
    abilityOverridden: json['abilityOverridden'] == true,
    ability: jsonStr(json['ability']),
    saveDc: jsonInt(json['saveDc']) ?? 0,
    attackBonus: jsonInt(json['attackBonus']) ?? 0,
    preparedMax: jsonInt(json['preparedMax']),
    spellsKnownMax: jsonInt(json['spellsKnownMax']),
    cantripsKnownMax: jsonInt(json['cantripsKnownMax']),
    maxSpellLevel: jsonInt(json['maxSpellLevel']) ?? 0,
    progression: jsonStrOrNull(json['progression']),
    hitPointCost: [
      for (final v in (json['hitPointCost'] as List?) ?? const [])
        if (jsonInt(v) case final int cost) cost,
    ],
    usesResource: jsonStrOrNull(json['usesResource']),
    cantripSaveDc: jsonInt(json['cantripSaveDc']),
    cantripAttackBonus: jsonInt(json['cantripAttackBonus']),
    criticalRange: jsonInt(json['criticalRange']) ?? 20,
    criticalRangeSource: jsonStrOrNull(json['criticalRangeSource']),
    saveAutoFail: jsonInt(json['saveAutoFail']),
  );
  final String classIndex;
  final String ability;
  final int saveDc;
  final int attackBonus;
  final int? preparedMax;
  final String? name;
  final bool abilityOverridden;
  final int? spellsKnownMax;
  final int? cantripsKnownMax;
  final int maxSpellLevel;
  final String? progression;
  final List<int> hitPointCost;
  final String? usesResource;
  final int? cantripSaveDc;
  final int? cantripAttackBonus;
  final int criticalRange;
  final String? criticalRangeSource;
  final int? saveAutoFail;
  bool get castsWithHitPoints => progression == 'hitPoints';
  bool get ritualsOnly => progression == 'ritualsOnly';
}

class ItemEffect {
  const ItemEffect({required this.itemName, required this.kind, this.target, this.value = 0});
  factory ItemEffect.fromJson(Map<String, dynamic> json) => ItemEffect(
    itemName: jsonStr(json['itemName']),
    kind: jsonStr(json['kind']),
    target: jsonStrOrNull(json['target']),
    value: jsonInt(json['value']) ?? 0,
  );
  final String itemName;
  final String kind;
  final String? target;
  final int value;
}

class Resistance {
  const Resistance({required this.damageType, this.source = '', this.label = ''});
  factory Resistance.fromJson(Map<String, dynamic> json) => Resistance(
    damageType: jsonStr(json['damageType']),
    source: jsonStr(json['source']),
    label: jsonStr(json['label']),
  );
  final String damageType;
  final String source;
  final String label;
}

class SheetDefense {
  const SheetDefense({required this.type, this.source = '', this.label = ''});
  factory SheetDefense.fromJson(Map<String, dynamic> json) => SheetDefense(
    type: jsonStr(json['type']),
    source: jsonStr(json['source']),
    label: jsonStr(json['label']),
  );
  final String type;
  final String source;
  final String label;
}

class ClassSaveDc {
  const ClassSaveDc({
    required this.classIndex,
    required this.name,
    required this.ability,
    required this.dc,
    required this.breakdownKey,
  });
  factory ClassSaveDc.fromJson(Map<String, dynamic> json) => ClassSaveDc(
    classIndex: jsonStr(json['classIndex']),
    name: jsonStr(json['name']),
    ability: jsonStr(json['ability']),
    dc: jsonInt(json['dc']) ?? 0,
    breakdownKey: jsonStr(json['breakdownKey']),
  );
  final String classIndex;
  final String name;
  final String ability;
  final int dc;
  final String breakdownKey;
}
