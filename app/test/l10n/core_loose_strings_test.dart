import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'source_scan.dart';

const _data = {
  'packages/core/lib/core/ui/text_fold.dart':
      'accent folding table for sorting and search, not shown to the user',
};

Set<String> _pending() =>
    File('test/l10n/core_pending.txt')
        .readAsLinesSync()
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .toSet();

void main() {
  test('converted files keep no user-facing text in the code', () {
    final pending = _pending();
    final offences = <String>[];
    for (final file in dartSources(coreRoots)) {
      if (pending.contains(file.path) || _data.containsKey(file.path)) continue;
      for (final literal in looseStrings(file.readAsStringSync())) {
        offences.add('${file.path}: $literal');
      }
    }
    expect(offences, isEmpty);
  });

  test('the pending list only names files that still need it', () {
    final stale = _pending().where((path) {
      final file = File(path);
      return !file.existsSync() || looseStrings(file.readAsStringSync()).isEmpty;
    });
    expect(stale, isEmpty);
  });
}
