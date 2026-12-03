import 'model_parsing.dart';

class ItemOverrides {
  const ItemOverrides({
    this.name,
    this.description,
    this.category,
    this.weight,
    this.system = const {},
  });

  factory ItemOverrides.fromJson(Object? raw) {
    final json = jsonMap(raw) ?? const {};
    return ItemOverrides(
      name: jsonStrOrNull(json['name']),
      description: jsonStrListOrNull(json['description']),
      category: jsonStrOrNull(json['category']),
      weight: jsonDouble(json['weight']),
      system: {
        for (final e in (jsonMap(json['system']) ?? const {}).entries)
          if (e.value != null) e.key: e.value,
      },
    );
  }

  final String? name;
  final List<String>? description;
  final String? category;
  final double? weight;

  final Map<String, dynamic> system;

  Map<String, dynamic> get _systemJson => {
    for (final e in system.entries)
      if (e.value != null) e.key: e.value,
  };

  Map<String, dynamic> toJson() {
    final systemJson = _systemJson;
    return {
      'name': ?name,
      'description': ?description,
      'category': ?category,
      'weight': ?weight,
      if (systemJson.isNotEmpty) 'system': systemJson,
    };
  }

  bool get isEmpty => toJson().isEmpty;

  Set<String> get definedFields => {
    ...toJson().keys.where((k) => k != 'system'),
    ..._systemJson.keys,
  };
}

class EffectiveItem {
  const EffectiveItem({
    required this.name,
    this.category = '',
    this.subcategory,
    this.weight,
    this.description = const [],
    this.system = const {},
    this.raw = const {},
  });

  factory EffectiveItem.fromJson(Object? raw) {
    final json = jsonMap(raw) ?? const {};
    return EffectiveItem(
      name: jsonStr(json['name']),
      category: jsonStr(json['category']),
      subcategory: jsonStrOrNull(json['subcategory']),
      weight: jsonDouble(json['weight']),
      description: jsonStrList(json['description']),
      system: jsonMap(json['system']) ?? const {},
      raw: json,
    );
  }

  final String name;

  final String category;
  final String? subcategory;
  final double? weight;

  final List<String> description;

  final Map<String, dynamic> system;

  final Map<String, dynamic> raw;

  String? get index => jsonStrOrNull(raw['index']);

  bool get isConsumable => category.toLowerCase() == 'consumable';
}
