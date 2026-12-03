import 'model_parsing.dart';

class ItemSummary {
  const ItemSummary({
    required this.id,
    required this.name,
    this.index,
    this.category,
    this.subcategory,
    this.costCp,
    this.weightLb,
    this.source,
    this.raw = const {},
  });

  factory ItemSummary.fromJson(Map<String, dynamic> json) => ItemSummary(
    id: jsonStr(json['id']),
    index: jsonStrOrNull(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    category: jsonStrOrNull(json['category']),
    subcategory: jsonStrOrNull(json['subcategory']),
    costCp: jsonInt(json['costCp']),
    weightLb: jsonDouble(json['weightLb']),
    source: jsonStrOrNull(json['source']),
    raw: json,
  );

  final String id;
  final String? index;
  final String name;
  final String? category;
  final String? subcategory;

  final String? source;

  bool get isHomebrew => source == null || source == 'homebrew';

  final int? costCp;
  final double? weightLb;

  final Map<String, dynamic> raw;
}
