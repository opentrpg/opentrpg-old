import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'source_scan.dart';

const _roots = ['packages/dnd5e/lib'];
const _translationData = 'packages/dnd5e/lib/i18n/';
const _data = {
  'packages/dnd5e/lib/characters/domain/character_format.dart':
      'accent folding table for sorting and search, not shown to the user',
  'packages/dnd5e/lib/encounter/domain/npc_name_tables_core.dart':
      'NPC generator name syllables and family names: content data',
  'packages/dnd5e/lib/encounter/domain/npc_name_tables_more.dart':
      'NPC generator name syllables and family names: content data',
};

Set<String> _pending() =>
    File('test/l10n/dnd5e_pending.txt')
        .readAsLinesSync()
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toSet();

void main() {
  test('converted D&D 5e files keep no user-facing text in the code', () {
    final pending = _pending();
    final offences = <String>[];
    for (final file in dartSources(_roots)) {
      if (pending.contains(file.path) || _data.containsKey(file.path)) continue;
      if (file.path.startsWith(_translationData)) continue;
      for (final literal in looseStrings(file.readAsStringSync())) {
        offences.add('${file.path}: $literal');
      }
    }
    expect(offences, isEmpty);
  });

  test('every data exemption names an existing file that still needs it', () {
    final stale = _data.keys.where((path) {
      final file = File(path);
      return !file.existsSync() || looseStrings(file.readAsStringSync()).isEmpty;
    });
    expect(stale, isEmpty);
  });

  test('the D&D 5e pending list only names files that still need it', () {
    final stale = _pending().where((path) {
      final file = File(path);
      return !file.existsSync() || looseStrings(file.readAsStringSync()).isEmpty;
    });
    expect(stale, isEmpty);
  });
}
