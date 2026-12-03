import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/systems/unsupported_system_ui.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import '../support/stress_system/stress_system.dart';

typedef _Terms = (String, String, String, String, String?);

Future<_Terms> _terms(WidgetTester tester, GameSystemUi system, String language) async {
  late _Terms terms;
  await tester.pumpWidget(
    MaterialApp(
      locale: Locale(language),
      supportedLocales: CoreLocalizations.supportedLocales,
      localizationsDelegates: coreLocalizationsDelegates,
      home: Builder(
        builder: (context) {
          final gm = system.gameMasterTerm(context);
          final currency = system.currencyTerm(context);
          terms = (
            gm.name,
            gm.short,
            currency.noun,
            currency.capitalized,
            system.accentColorTexts(context)?.title,
          );
          return const SizedBox.shrink();
        },
      ),
    ),
  );
  return terms;
}

void main() {
  testWidgets('the unsupported system uses generic terms and no accent colors', (tester) async {
    const system = UnsupportedSystemUi('x');
    expect(await _terms(tester, system, 'en'), ('Game Master', 'GM', 'money', 'Money', null));
    expect(await _terms(tester, system, 'es'), (
      'Director de juego',
      'DJ',
      'dinero',
      'Dinero',
      null,
    ));
  });

  testWidgets('the Stress system brings its own terms', (tester) async {
    expect(await _terms(tester, const StressSystem(), 'en'), (
      'Supervisor',
      'Sup.',
      'scrip',
      'Scrip',
      null,
    ));
  });

  testWidgets('D&D 5e keeps the Dungeon Master, gold and class colors', (tester) async {
    const system = Dnd5eUi();
    expect(await _terms(tester, system, 'en'), (
      'Dungeon Master',
      'DM',
      'gold',
      'Gold',
      'Class colors',
    ));
    expect(await _terms(tester, system, 'es'), (
      'Dungeon Master',
      'DM',
      'oro',
      'Oro',
      'Colores de clase',
    ));
  });

  testWidgets('D&D 5e explains the class colors with and without the palette', (tester) async {
    late AccentColorTexts texts;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) {
            texts = const Dnd5eUi().accentColorTexts(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    expect(texts.hint, 'Cards and panels are tinted with the class color.');
    expect(
      texts.hintWithPalette('Ember'),
      'Cards and panels are tinted with the class color. '
      'With Ember it is recommended to turn it off.',
    );
  });
}
