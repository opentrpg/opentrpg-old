import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_dnd5e/dnd5e_events.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'rest_requests_fixtures.dart';

void main() {
  group('My session · level granted', () {
    testWidgets('with a pending level the wizard opens by itself and cannot be closed', (
      tester,
    ) async {
      final (fakes: _, characters: _, hub: _, :router) = await pumpPlayerSession(
        tester,
        character: makeCharacterJson(status: 'Active', pendingLevelUpTo: 4),
      );
      expect(find.byKey(const Key('level-up-card'), skipOffstage: false), findsOneWidget);
      expect(find.text('You can go up to level 4!', skipOffstage: false), findsOneWidget);
      expect(locationOf(router), '/characters/ch1/level-up');
    });

    testWidgets('without a pending level there is no card', (tester) async {
      await pumpPlayerSession(tester);
      expect(find.byKey(const Key('level-up-card')), findsNothing);
    });

    testWidgets('levelUp.granted notifies the owner and shows the card', (tester) async {
      final (fakes: _, :characters, :hub, router: _) = await pumpPlayerSession(tester);
      expect(find.byKey(const Key('level-up-card')), findsNothing);

      characters.setPendingLevelUp('ch1', 4);
      hub.emit(const LevelUpGranted(campaignId: 'c1', characterId: 'ch1'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('realtime-notice-level-up')), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('realtime-notice-level-up')),
          matching: find.text('You can go up to level 4!'),
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('level-up-card'), skipOffstage: false), findsOneWidget);
    });

    testWidgets('levelUp.granted for another character does not notify', (tester) async {
      final (fakes: _, :characters, :hub, router: _) = await pumpPlayerSession(tester);
      characters.setPendingLevelUp('ch1', 4);
      hub.emit(const LevelUpGranted(campaignId: 'c1', characterId: 'ch2'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('realtime-notice-level-up')), findsNothing);
    });
  });

  group('membership.removed', () {
    testWidgets('removes the player from the campaign with a notice', (tester) async {
      final (fakes: _, characters: _, :hub, router: _) = await pumpPlayerSession(tester);
      expect(find.byKey(const Key('campaign-title')), findsOneWidget);

      hub.emit(const MembershipRemoved(campaignId: 'c1'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('campaign-title')), findsNothing);
      expect(find.text('You are no longer part of this campaign'), findsOneWidget);
    });
  });
}
