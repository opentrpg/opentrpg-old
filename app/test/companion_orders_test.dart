import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'companion_fixtures.dart';
import 'companion_orders_fixtures.dart';
import 'helpers/character_fakes.dart';

FakeCharactersRepository _repo(
  Map<String, dynamic> feature,
  Map<String, dynamic> companion, {
  List<Map<String, dynamic>>? resources,
}) => FakeCharactersRepository(
  characters: [
    {
      ...makeCharacterJson(
        status: 'Active',
        combat: makeCombatJson(resources: resources),
      ),
      'companionFeature': feature,
      'companionPending': false,
      'companion': companion,
      'companions': [companion],
    },
  ],
);

String _text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;

void main() {
  testWidgets('thralls act before or after the owner and spend the counters they share per round', (
    tester,
  ) async {
    final reaction = thrallReactionResourceJson();
    final bonus = thrallBonusResourceJson();
    final characters = _repo(
      thrallOrdersFeatureJson(),
      thrallOrdersCompanionJson(),
      resources: [reaction, bonus],
    );
    await pumpCompanion(tester, characters: characters);

    expect(_text(tester, 'companion-rule-0'), 'Acts just before or after you, as you choose');
    expect(_text(tester, 'companion-rule-1'), 'Commanding it costs nothing');
    expect(find.text('Shared by all companions each round'), findsOneWidget);
    expect(find.byKey(const Key('companion-without-orders')), findsNothing);
    expect(_text(tester, 'companion-shared-reaccion-left'), 'Reacción del séquito: 0 of 1');
    expect(
      tester.widget<TextButton>(find.byKey(const Key('companion-shared-reaccion'))).onPressed,
      isNull,
    );
    expect(
      _text(tester, 'companion-shared-adicional-left'),
      'Acción adicional del séquito: 1 of 1',
    );

    await tapCompanion(tester, 'companion-shared-adicional');

    expect(characters.resourceSpends, [(id: bonus['id'] as String, amount: 1)]);
    expect(
      _text(tester, 'companion-shared-adicional-left'),
      'Acción adicional del séquito: 0 of 1',
    );
  });

  testWidgets('a cohort acts on the captain turn and shows what it does without orders', (
    tester,
  ) async {
    await pumpCompanion(
      tester,
      characters: _repo(cohortOrdersFeatureJson(), cohortOrdersCompanionJson()),
    );

    expect(_text(tester, 'companion-rule-0'), 'Acts on your turn');
    expect(_text(tester, 'companion-rule-1'), 'Commanding it costs a bonus action');
    expect(
      find.descendant(
        of: find.byKey(const Key('companion-without-orders')),
        matching: find.text('Without orders: Texto de ejemplo: actúa por su cuenta.'),
      ),
      findsOneWidget,
    );
    expect(find.text('Shared by all companions each round'), findsNothing);
  });

  testWidgets('a familiar attacks with its reaction once per turn and channels spells', (
    tester,
  ) async {
    await pumpCompanion(
      tester,
      characters: _repo(familiarOrdersFeatureJson(), familiarOrdersCompanionJson()),
    );

    expect(
      _text(tester, 'companion-rule-1'),
      'Your action or bonus action lets it attack with its reaction, once per turn',
    );
    expect(
      _text(tester, 'companion-rule-2'),
      'Your spells can be cast through it, except Touch range',
    );
    expect(
      find.descendant(
        of: find.byKey(const Key('companion-spell-channel')),
        matching: find.text('Texto de ejemplo: lanzas a través del familiar.'),
      ),
      findsOneWidget,
    );
  });
}
