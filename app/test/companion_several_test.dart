import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'companion_fixtures.dart';

void main() {
  group('several companions with a closed list', () {
    Map<String, dynamic> creature(String index, String name, double cr, String text) => {
      'index': index,
      'name': name,
      'type': 'construct',
      'size': 'Small',
      'challengeRating': cr,
      'challengeRatingText': text,
    };
    FakeCharactersRepository repo() => FakeCharactersRepository(
      characters: [
        {
          ...makeCharacterJson(status: 'Active', combat: makeCombatJson()),
          'companionFeature': {
            ...makeCompanionFeatureJson(),
            'creatures': {
              'indexes': [
                'sequito-ejemplo-titere',
                'sequito-ejemplo-penumbra',
                'sequito-ejemplo-mole',
              ],
              'filter': null,
              'options': [
                creature('sequito-ejemplo-titere', 'Títere de ejemplo', 0.25, '1/4'),
                creature('sequito-ejemplo-penumbra', 'Penumbra de ejemplo', 0.5, '1/2'),
                creature('sequito-ejemplo-mole', 'Mole de ejemplo', 1, '1'),
              ],
            },
            'group': {
              'maxCount': 2,
              'maxCountText': 'owner:prof',
              'challengeBudget': 1.0,
              'challengeBudgetText': '1',
            },
          },
          'companionPending': false,
          'companions': [
            {
              ...makeCompanionJson(
                beastIndex: 'sequito-ejemplo-titere',
                beastName: 'Títere de ejemplo',
                name: 'Uno',
              ),
              'type': 'construct',
              'features': [
                {'level': 3, 'text': 'Obedece órdenes sencillas.'},
              ],
            },
          ],
        },
      ],
    );
    testWidgets('adds another within the CR budget and follows it by its id', (tester) async {
      final characters = repo();
      await pumpCompanion(tester, characters: characters);

      expect(find.text('1 of 2 companions · Total max. CR 1'), findsOneWidget);
      expect(find.byKey(const Key('companion-feature-3')), findsOneWidget);
      await tapCompanion(tester, 'companion-add');
      expect(find.text('CR available: 0,75.'), findsOneWidget);
      expect(
        tester
            .widget<ListTile>(find.byKey(const Key('companion-creature-sequito-ejemplo-mole')))
            .enabled,
        isFalse,
      );
      await tester.tap(find.byKey(const Key('companion-creature-sequito-ejemplo-penumbra')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('companion-name')), 'Dos');
      await tester.tap(find.byKey(const Key('companion-name-save')));
      await tester.pumpAndSettle();

      expect(characters.companionAdds.single, (
        beastIndex: 'sequito-ejemplo-penumbra',
        name: 'Dos',
      ));
      expect(find.byKey(const Key('companion-card-1')), findsOneWidget);
      expect(find.text('Companion: Dos'), findsOneWidget);
      expect(find.byKey(const Key('companion-add')), findsNothing);

      final second = find.byKey(const Key('companion-card-1'));
      await tester.enterText(
        find.descendant(of: second, matching: find.byKey(const Key('companion-hp-amount'))),
        '3',
      );
      final minus = find.descendant(
        of: second,
        matching: find.byKey(const Key('companion-hp-minus')),
      );
      await tester.ensureVisible(minus);
      await tester.tap(minus);
      await tester.pumpAndSettle();
      expect(characters.companionHpCalls.single, (delta: -3, current: null));
      expect(characters.companionIdCalls, ['cp2']);
    });
    testWidgets('the player dismisses one of their companions', (tester) async {
      final characters = repo();
      await pumpCompanion(tester, characters: characters);

      await tapCompanion(tester, 'companion-menu');
      expect(find.text('Change creature'), findsOneWidget);
      await tester.tap(find.text('Remove companion'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(characters.companionIdCalls, ['cp1']);
      expect(find.byKey(const Key('companion-pending')), findsOneWidget);
      expect(find.text('Familiar de ejemplo: choose a creature from the list.'), findsOneWidget);
    });
  });
}
