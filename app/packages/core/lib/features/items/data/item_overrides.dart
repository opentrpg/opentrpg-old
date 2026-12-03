import 'model_parsing.dart';

class ItemOverrides {
  const ItemOverrides({
    this.name,
    this.description,
    this.category,
    this.weightLb,
    this.effects,
    this.system = const {},
  });

  static const coreFields = {'name', 'description', 'category', 'weightLb', 'effects'};

  factory ItemOverrides.fromJson(Object? raw) {
    final json = jsonMap(raw) ?? const {};
    return ItemOverrides(
      name: jsonStrOrNull(json['name']),
      description: jsonStrListOrNull(json['description']),
      category: jsonStrOrNull(json['category']),
      weightLb: jsonDouble(json['weightLb']),
      effects: jsonStrListOrNull(json['effects']),
      system: {
        for (final e in json.entries)
          if (!coreFields.contains(e.key) && e.value != null) e.key: e.value,
      },
    );
  }

  final String? name;
  final List<String>? description;
  final String? category;
  final double? weightLb;
  final List<String>? effects;

  final Map<String, dynamic> system;

  Map<String, dynamic> toJson() => {
    'name': ?name,
    'description': ?description,
    'category': ?category,
    'weightLb': ?weightLb,
    'effects': ?effects,
    for (final e in system.entries)
      if (e.value != null) e.key: e.value,
  };

  bool get isEmpty => toJson().isEmpty;

  Set<String> get definedFields => toJson().keys.toSet();
}

class EffectiveItem {
  const EffectiveItem({
    required this.name,
    this.category = '',
    this.subcategory,
    this.weightLb,
    this.costCp,
    this.effects = const [],
    this.description = const [],
    this.raw = const {},
  });

  factory EffectiveItem.fromJson(Object? raw) {
    final json = jsonMap(raw) ?? const {};
    return EffectiveItem(
      name: jsonStr(json['name']),
      category: jsonStr(json['category']),
      subcategory: jsonStrOrNull(json['subcategory']),
      weightLb: jsonDouble(json['weightLb']),
      costCp: jsonInt(json['costCp']),
      effects: jsonStrList(json['effects']),
      description: jsonStrList(json['description']),
      raw: json,
    );
  }

  final String name;

  final String category;
  final String? subcategory;
  final double? weightLb;

  final int? costCp;
  final List<String> effects;
  final List<String> description;

  final Map<String, dynamic> raw;

  String? get index => jsonStrOrNull(raw['index']);

  bool get isConsumable => category.toLowerCase() == 'consumable';
}
