import 'package:opentrpg_core/core/catalog/content_original.dart';

import 'json_readers.dart';

class Trinket {
  const Trinket({
    required this.roll,
    required this.templateId,
    required this.index,
    required this.name,
    this.description = '',
  });

  factory Trinket.fromJson(Map<String, dynamic> json) => Trinket(
    roll: jsonInt(json['roll']) ?? 0,
    templateId: jsonStr(json['templateId']),
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
    description: jsonStr(json['description']),
  );

  final int roll;
  final String templateId;
  final String index;
  final String name;
  final String description;
}

class RollTableEntry {
  const RollTableEntry({required this.from, required this.to, required this.text});

  factory RollTableEntry.fromJson(Map<String, dynamic> json) {
    final from = jsonInt(json['from']) ?? 0;
    return RollTableEntry(from: from, to: jsonInt(json['to']) ?? from, text: jsonStr(json['text']));
  }

  final int from;
  final int to;
  final String text;

  String get range => from == to ? '$from' : '$from–$to';
}

class RollTable {
  const RollTable({
    required this.key,
    required this.name,
    required this.dice,
    this.classIndex,
    this.subclassIndex,
    this.source,
    this.entries = const [],
    this.language,
    this.original,
  });

  factory RollTable.fromJson(Map<String, dynamic> json) => RollTable(
    language: contentLanguageOf(json),
    original: ContentOriginal.fromJson(json['original']),
    key: jsonStr(json['key']),
    name: jsonStr(json['name'], jsonStr(json['key'])),
    dice: jsonStr(json['dice'], 'd100'),
    classIndex: jsonStrOrNull(json['classIndex']),
    subclassIndex: jsonStrOrNull(json['subclassIndex']),
    source: jsonStrOrNull(json['source']),
    entries: jsonObjects(json['entries'], RollTableEntry.fromJson),
  );

  final String key;
  final String name;

  final String dice;
  final String? classIndex;
  final String? subclassIndex;
  final String? source;
  final List<RollTableEntry> entries;

  final String? language;
  final ContentOriginal? original;

  int get faces => int.tryParse(dice.toLowerCase().replaceFirst('d', '')) ?? 0;

  int? parseRoll(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty || int.tryParse(trimmed) == null) return null;
    var value = int.parse(trimmed);
    if (faces == 100 && value == 0) value = 100;
    return value >= 1 && value <= faces ? value : null;
  }

  RollTableEntry? entryFor(int roll) =>
      entries.where((e) => roll >= e.from && roll <= e.to).firstOrNull;
}
