import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';

import 'package:opentrpg_core/core/catalog/content_original.dart';

import 'json_readers.dart';

class OptionDetail {
  const OptionDetail({
    required this.index,
    required this.name,
    required this.setId,
    required this.setName,
    this.description = const [],
    this.prerequisitesText,
    this.trigger,
    this.category,
    this.repeatable = false,
    this.source,
    this.provenance,
    this.language,
    this.original,
  });

  factory OptionDetail.fromJson(Map<String, dynamic> json) => OptionDetail(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    setId: jsonStr(json['setId']),
    setName: jsonStr(json['setName'], jsonStr(json['setId'])),
    description: jsonStrList(json['description']),
    prerequisitesText: jsonStrOrNull(json['prerequisitesText']),
    trigger: jsonStrOrNull(json['trigger']),
    category: jsonStrOrNull(json['category']),
    repeatable: jsonBool(json['repeatable']),
    source: jsonStrOrNull(json['source']),
    provenance: CatalogProvenance.fromJson(json['provenance']),
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
  );

  final String index;
  final String name;
  final String setId;
  final String setName;
  final List<String> description;
  final String? prerequisitesText;
  final String? trigger;
  final String? category;
  final bool repeatable;
  final String? source;
  final CatalogProvenance? provenance;
  final String? language;
  final ContentOriginal? original;
}
