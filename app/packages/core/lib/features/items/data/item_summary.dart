import '../../../core/catalog/content_original.dart';
import 'model_parsing.dart';

class ItemSummary {
  const ItemSummary({
    required this.id,
    required this.name,
    this.index,
    this.category,
    this.subcategory,
    this.cost,
    this.weight,
    this.source,
    this.system = const {},
    this.raw = const {},
    this.language,
    this.original,
  });

  factory ItemSummary.fromJson(Map<String, dynamic> json) => ItemSummary(
    id: jsonStr(json['id']),
    index: jsonStrOrNull(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    category: jsonStrOrNull(json['category']),
    subcategory: jsonStrOrNull(json['subcategory']),
    cost: jsonInt(json['cost']),
    weight: jsonDouble(json['weight']),
    source: jsonStrOrNull(json['source']),
    system: jsonMap(json['system']) ?? const {},
    raw: json,
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
  );

  final String id;
  final String? index;
  final String name;
  final String? category;
  final String? subcategory;

  final String? source;

  bool get isHomebrew => source == null || source == 'homebrew';

  final int? cost;
  final double? weight;

  final Map<String, dynamic> system;

  final Map<String, dynamic> raw;

  final String? language;
  final ContentOriginal? original;

  String get originalName => original?.name ?? name;
}
