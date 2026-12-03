import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_dnd5e/characters/domain/rest_descriptions.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/rest_section.dart'
    show expectedShortRestHealing;

import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import 'helpers/character_fakes.dart';
import 'rest_requests_fixtures.dart';

void main() {
  group('CharacterDetail and PartyMember', () {
    test('they read pendingRest and pendingLevelUpTo', () {
      final character = CharacterDetail.fromJson(
        makeCharacterJson(
          status: 'Active',
          pendingRest: {
            'id': 'rr1',
            'kind': 'Short',
            'hitDice': {'fighter': 2},
            'requestedAt': '2026-10-01T20:00:00Z',
          },
          pendingLevelUpTo: 4,
        ),
      );
      expect(character.pendingLevelUpTo, 4);
      expect(character.pendingRest!.id, 'rr1');
      expect(character.pendingRest!.kind, 'short');
      expect(restHitDice(character.pendingRest!), {'fighter': 2});
      expect(const Dnd5eUi().describeRest(character.pendingRest!), 'short rest (2 dice)');

      final none = CharacterDetail.fromJson(makeCharacterJson(status: 'Active'));
      expect(none.pendingRest, isNull);
      expect(none.pendingLevelUpTo, isNull);
    });

    test('the expected healing adds the dice and the Constitution modifier', () {
      final character = CharacterDetail.fromJson(makeCharacterJson(status: 'Active'));
      expect(expectedShortRestHealing(character, {'fighter': 2}), '2d10 + 4');
      expect(expectedShortRestHealing(character, {}), isNull);
    });
  });

  group('My session · rests', () {
    testWidgets('requests a short rest with 2 dice and waits for the DM', (tester) async {
      final (fakes: _, :characters, hub: _, router: _) = await pumpPlayerSession(tester);
      await tapKeyAndSettle(tester, 'player-subview-detail');

      expect(find.byKey(const Key('rest-short')), findsNothing);
      await tapKeyAndSettle(tester, 'rest-request-short');
      expect(find.text('Fighter (d10)\n3 of 3 left'), findsOneWidget);
      expect(find.text('No hit dice: only short rest resources will recharge.'), findsOneWidget);
      await tapKeyAndSettle(tester, 'hit-dice-fighter-plus');
      await tapKeyAndSettle(tester, 'hit-dice-fighter-plus');
      expect(find.text('Expected healing: 2d10 + 4'), findsOneWidget);
      await tapKeyAndSettle(tester, 'rest-request-short-confirm');

      expect(characters.restRequests, hasLength(1));
      expect(characters.restRequests.single.kind, 'short');
      expect(characters.restRequests.single.hitDice, {'fighter': 2});
      expect(find.text('Short rest request sent to the DM.'), findsOneWidget);
      expect(find.byKey(const Key('rest-pending')), findsOneWidget);
      expect(find.text('Waiting for the DM · short rest (2 dice)'), findsOneWidget);
      expect(find.byKey(const Key('rest-request-short')), findsNothing);

      await tapKeyAndSettle(tester, 'rest-cancel');
      expect(characters.restCancellations, 1);
      expect(find.byKey(const Key('rest-pending')), findsNothing);
      expect(find.byKey(const Key('rest-request-short')), findsOneWidget);
      expect(find.text('Rest approved'), findsNothing);
    });

    testWidgets('requests a long rest with confirmation', (tester) async {
      final (fakes: _, :characters, hub: _, router: _) = await pumpPlayerSession(tester);
      await tapKeyAndSettle(tester, 'player-subview-detail');

      await tapKeyAndSettle(tester, 'rest-request-long');
      expect(characters.restRequests, isEmpty);
      await tapKeyAndSettle(tester, 'confirm-action');

      expect(characters.restRequests, hasLength(1));
      expect(characters.restRequests.single.kind, 'long');
      expect(characters.restRequests.single.hitDice, isEmpty);
      expect(find.text('Waiting for the DM · long rest'), findsOneWidget);
    });

    testWidgets('when the rest is approved it notifies with "Rest approved"', (tester) async {
      final (fakes: _, :characters, :hub, router: _) = await pumpPlayerSession(tester);
      await tapKeyAndSettle(tester, 'player-subview-detail');
      await tapKeyAndSettle(tester, 'rest-request-long');
      await tapKeyAndSettle(tester, 'confirm-action');
      expect(find.byKey(const Key('rest-pending')), findsOneWidget);

      characters.approvePendingRest('ch1', hitPointsCurrent: 28);
      hub.emit(const RestRequestUpdated(campaignId: 'c1', characterId: 'ch1', entityId: 'rr1'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('rest-pending')), findsNothing);
      expect(find.text('Rest approved'), findsOneWidget);
      expect(find.byKey(const Key('rest-request-long')), findsOneWidget);
    });

    testWidgets('with a pending request the card is shown when the sheet opens', (tester) async {
      await pumpPlayerSession(
        tester,
        character: makeCharacterJson(
          status: 'Active',
          pendingRest: {
            'id': 'rr9',
            'kind': 'Short',
            'hitDice': {'fighter': 1},
            'requestedAt': '2026-10-01T20:00:00Z',
          },
        ),
      );
      await tapKeyAndSettle(tester, 'player-subview-detail');
      expect(find.text('Waiting for the DM · short rest (1 die)'), findsOneWidget);
    });
  });
}
