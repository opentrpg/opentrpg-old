import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'source_scan.dart';

Map<String, Object?> _catalog(String locale) {
  final file = File('packages/dnd5e/lib/l10n/dnd5e_$locale.arb');
  return (jsonDecode(file.readAsStringSync()) as Map).cast<String, Object?>();
}

Iterable<String> _ids(Map<String, Object?> catalog) =>
    catalog.keys.where((k) => !k.startsWith('@'));

Future<Dnd5eLocalizations> _fromContext(
  WidgetTester tester,
  Locale locale,
  List<LocalizationsDelegate<dynamic>> delegates,
) async {
  late Dnd5eLocalizations found;
  await tester.pumpWidget(
    Localizations(
      locale: locale,
      delegates: delegates,
      child: Builder(
        builder: (context) {
          found = context.l5e;
          return const SizedBox();
        },
      ),
    ),
  );
  return found;
}

void main() {
  test('Spanish names spells "conjuros", never "hechizos"', () {
    final spanish = _catalog('es');
    final mixed = [
      for (final id in _ids(spanish))
        if (RegExp(r'\bhechizos?\b', caseSensitive: false).hasMatch('${spanish[id]}')) id,
    ];
    expect(mixed, isEmpty);
  });

  test('Spanish loads and translates the D&D 5e catalog', () async {
    final es = await Dnd5eLocalizations.delegate.load(const Locale('es'));
    expect(es.combatItemsUse, 'Usar');
    expect(es.dmSheetDamaged('Thorin', 4), 'Thorin recibe 4 de daño.');
    final en = await Dnd5eLocalizations.delegate.load(const Locale('en'));
    expect(en.combatItemsUse, 'Use');
  });

  test('Spanish has exactly the ids of the English template', () {
    expect(_ids(_catalog('es')).toSet(), _ids(_catalog('en')).toSet());
  });

  test('every id of the D&D 5e catalog is used', () {
    final code = dartSources(const ['packages/dnd5e/lib'])
        .map((f) => f.readAsStringSync())
        .join('\n');
    final unused = _ids(_catalog('en')).where((id) => !RegExp('\\.$id\\b').hasMatch(code));
    expect(unused, isEmpty);
  });

  testWidgets('without the delegate the active locale is looked up', (tester) async {
    final es = await _fromContext(tester, const Locale('es'), const [
      DefaultWidgetsLocalizations.delegate,
    ]);
    expect(es.combatItemsUse, 'Usar');
  });

  testWidgets('an unsupported locale falls back to English', (tester) async {
    final other = await _fromContext(tester, const Locale('fr'), const [
      DefaultWidgetsLocalizations.delegate,
    ]);
    expect(other.combatItemsUse, 'Use');
  });
}
