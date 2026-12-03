import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import 'source_scan.dart';

Map<String, Object?> _catalog(String locale) {
  final file = File('packages/core/lib/l10n/core_$locale.arb');
  return (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>();
}

Iterable<String> _ids(Map<String, Object?> catalog) =>
    catalog.keys.where((k) => !k.startsWith('@'));

void main() {
  test('Spanish loads and translates the core catalog', () async {
    final es = await CoreLocalizations.delegate.load(const Locale('es'));
    expect(es.loginSubmit, 'Entrar');
    final en = await CoreLocalizations.delegate.load(const Locale('en'));
    expect(en.loginSubmit, 'Sign in');
  });

  test('Spanish has exactly the ids of the English template', () {
    expect(_ids(_catalog('es')).toSet(), _ids(_catalog('en')).toSet());
  });

  test('every id of the core catalog is used', () {
    final code = dartSources(searchRoots).map((f) => f.readAsStringSync()).join('\n');
    final unused = _ids(_catalog('en')).where((id) => !RegExp('\\.$id\\b').hasMatch(code));
    expect(unused, isEmpty);
  });
}
