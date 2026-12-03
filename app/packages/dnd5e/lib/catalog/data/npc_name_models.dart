import 'json_readers.dart';

class NpcNameTable {
  const NpcNameTable({
    this.index = '',
    this.races = const [],
    required this.starts,
    this.middles = const [''],
    required this.ends,
    this.families = const [],
  });

  factory NpcNameTable.fromJson(Map<String, dynamic> json) {
    final middles = jsonStrList(json['middles']);
    return NpcNameTable(
      index: jsonStr(json['index']),
      races: jsonStrList(json['races']),
      starts: jsonStrList(json['starts']),
      middles: middles.isEmpty ? const [''] : middles,
      ends: jsonStrList(json['ends']),
      families: jsonStrList(json['families']),
    );
  }

  final String index;
  final List<String> races;
  final List<String> starts;
  final List<String> middles;
  final List<String> ends;
  final List<String> families;

  bool get isGeneric => races.isEmpty;

  bool get isUsable => starts.isNotEmpty && ends.isNotEmpty;
}
