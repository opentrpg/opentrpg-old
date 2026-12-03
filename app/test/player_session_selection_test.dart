import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/character_fakes.dart';
import 'player_session_fixtures.dart';

void main() {
  group('My session', () {
    testWidgets('never links another player\'s sheet', (tester) async {
      await pumpPlayerSession(tester);

      expect(find.text('Elara'), findsNothing);
      expect(find.byKey(const Key('player-character-select')), findsNothing);
    });

    testWidgets('with several active characters you choose which one to play', (tester) async {
      await pumpPlayerSession(
        tester,
        characters: [
          makeCharacterJson(status: 'Active', combat: makeCombatJson()),
          makeCharacterJson(id: 'ch3', name: 'Brom', status: 'Active', combat: makeCombatJson()),
          makeCharacterJson(id: 'ch2', name: 'Elara', ownerUserId: 'p2', status: 'Active'),
        ],
      );

      expect(find.byKey(const Key('player-character-select')), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('player-character-select')));
      expect(find.text('Elara'), findsNothing);
      await tapAndSettle(tester, find.text('Brom · Fighter 3').last);
      expect(find.text('Brom · Fighter 3'), findsOneWidget);
      expect(find.text('Thorin · Fighter 3'), findsNothing);
      expect(find.byKey(const Key('player-combat')), findsOneWidget);
    });

    testWidgets('without an active character it warns and offers to create one with the wizard', (
      tester,
    ) async {
      final fakes = await pumpPlayerSession(
        tester,
        characters: [
          makeCharacterJson(id: 'ch2', name: 'Elara', ownerUserId: 'p2', status: 'Active'),
        ],
      );

      expect(find.text('You have no character in this campaign'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('player-create-character')));

      expect(find.byKey(const Key('wizard-step-title')), findsOneWidget);
      expect(find.byKey(const Key('character-name')), findsNothing);
      expect(fakes.characters.created, isEmpty);
    });
  });
}
