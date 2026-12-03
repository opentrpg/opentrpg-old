import 'json_readers.dart';

class StartingItem {
  const StartingItem({
    required this.item,
    this.templateId,
    required this.name,
    this.quantity = 1,
    this.contents,
    this.originalName,
  });

  factory StartingItem.fromJson(Map<String, dynamic> json) {
    final contents = jsonObjects(json['contents'], StartingItem.fromJson);
    return StartingItem(
      item: jsonStr(json['item']),
      templateId: jsonStrOrNull(json['templateId']),
      name: jsonStr(json['name'], jsonStr(json['item'])),
      quantity: jsonInt(json['quantity']) ?? 1,
      contents: contents.isEmpty ? null : contents,
      originalName: jsonStrOrNull(json['originalName']),
    );
  }

  final String item;
  final String? templateId;
  final String name;
  final int quantity;

  final List<StartingItem>? contents;

  final String? originalName;
}

class StartingCategoryPick {
  const StartingCategoryPick({
    required this.category,
    required this.name,
    this.choose = 1,
    this.proficientOnly = false,
  });

  factory StartingCategoryPick.fromJson(Map<String, dynamic> json) => StartingCategoryPick(
    category: jsonStr(json['category']),
    name: jsonStr(json['name'], jsonStr(json['category'])),
    choose: jsonInt(json['choose']) ?? 1,
    proficientOnly: jsonBool(json['proficientOnly']),
  );

  final String category;
  final String name;
  final int choose;

  final bool proficientOnly;
}

class StartingEquipmentOption {
  const StartingEquipmentOption({
    required this.label,
    this.items = const [],
    this.categories = const [],
    this.proficiencies = const [],
  });

  factory StartingEquipmentOption.fromJson(Map<String, dynamic> json) => StartingEquipmentOption(
    label: jsonStr(json['label']),
    items: jsonObjects(json['items'], StartingItem.fromJson),
    categories: jsonObjects(json['categories'], StartingCategoryPick.fromJson),
    proficiencies: jsonStrList(json['proficiencies']),
  );

  final String label;
  final List<StartingItem> items;
  final List<StartingCategoryPick> categories;

  final List<String> proficiencies;
}

class StartingEquipmentChoice {
  const StartingEquipmentChoice({
    required this.description,
    this.choose = 1,
    this.options = const [],
  });

  factory StartingEquipmentChoice.fromJson(Map<String, dynamic> json) => StartingEquipmentChoice(
    description: jsonStr(json['description']),
    choose: jsonInt(json['choose']) ?? 1,
    options: jsonObjects(json['options'], StartingEquipmentOption.fromJson),
  );

  final String description;
  final int choose;
  final List<StartingEquipmentOption> options;
}

class StartingGold {
  const StartingGold({required this.dice, this.multiplier = 1});

  factory StartingGold.fromJson(Map<String, dynamic> json) =>
      StartingGold(dice: jsonStr(json['dice']), multiplier: jsonInt(json['multiplier']) ?? 1);

  final String dice;
  final int multiplier;

  ({int count, int sides})? get parsed {
    final m = RegExp(r'^\s*(\d+)\s*d\s*(\d+)\s*$', caseSensitive: false).firstMatch(dice);
    if (m == null) return null;
    final count = int.parse(m.group(1)!);
    final sides = int.parse(m.group(2)!);
    return count > 0 && sides > 0 ? (count: count, sides: sides) : null;
  }
}

class StartingEquipment {
  const StartingEquipment({
    this.fixed = const [],
    this.choices = const [],
    this.gold,
    this.fixedGoldCp,
  });

  factory StartingEquipment.fromJson(Map<String, dynamic> json) => StartingEquipment(
    fixed: jsonObjects(json['fixed'], StartingItem.fromJson),
    choices: jsonObjects(json['choices'], StartingEquipmentChoice.fromJson),
    gold: jsonMap(json['gold']).let(StartingGold.fromJson),
    fixedGoldCp: jsonInt(json['fixedGoldCp']),
  );

  final List<StartingItem> fixed;
  final List<StartingEquipmentChoice> choices;
  final StartingGold? gold;
  final int? fixedGoldCp;
}

class EquipmentCategoryItem {
  const EquipmentCategoryItem({required this.templateId, required this.index, required this.name});

  factory EquipmentCategoryItem.fromJson(Map<String, dynamic> json) => EquipmentCategoryItem(
    templateId: jsonStr(json['templateId']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
  );

  final String templateId;
  final String index;
  final String name;
}

class EquipmentCategory {
  const EquipmentCategory({required this.index, required this.name, this.items = const []});

  factory EquipmentCategory.fromJson(Map<String, dynamic> json) => EquipmentCategory(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    items: jsonObjects(json['items'], EquipmentCategoryItem.fromJson),
  );

  final String index;
  final String name;
  final List<EquipmentCategoryItem> items;
}
