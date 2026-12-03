import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

Directory srdSeed() {
  var dir = Directory.current.absolute;
  while (true) {
    final server = Directory('${dir.path}/server');
    if (server.existsSync()) {
      final found = server
          .listSync(recursive: true, followLinks: false)
          .whereType<Directory>()
          .where((d) => d.path.replaceAll('\\', '/').endsWith('seed/srd'))
          .firstOrNull;
      if (found != null) return found;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) throw StateError('seed/srd not found');
    dir = parent;
  }
}

List<Map<String, dynamic>> srdSeedFile(String name) {
  final file = File('${srdSeed().path}/5e-SRD-$name.json');
  return (jsonDecode(file.readAsStringSync()) as List).cast<Map<String, dynamic>>();
}

List<String> srdIndexes(String name) => [for (final e in srdSeedFile(name)) e['index'] as String];

void expectCovered(GlossaryGroup group, Iterable<String> indexes) {
  final terms = glossaryOf(group);
  final missing = [
    for (final i in indexes)
      if (!terms.containsKey(i)) i,
  ];
  expect(missing, isEmpty, reason: '$group without translation');
  for (final i in indexes) {
    expect(terms[i]!.trim(), isNotEmpty, reason: '$group: $i');
  }
}
