import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('character list', () {
    testWidgets('shows one card per character in the characters tab', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(id: 'ch1', name: 'Thorin', status: 'Active'),
          makeCharacterJson(id: 'ch2', name: 'Elara', ownerUserId: null),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/campaigns/c1/characters');

      expect(find.byKey(const Key('character-ch1')), findsOneWidget);
      expect(find.byKey(const Key('character-ch2')), findsOneWidget);
      expect(find.text('Thorin'), findsOneWidget);
      expect(find.text('Human · Fighter 3 · Level 3'), findsNWidgets(2));
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Draft'), findsOneWidget);
      expect(find.text('HP 20 / 28'), findsOneWidget);
      expect(find.text('New character'), findsOneWidget);
    });

    testWidgets('a player opens only their own characters while the DM opens all', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [
          makeCharacterJson(id: 'ch1', name: 'Thorin', status: 'Active'),
          makeCharacterJson(id: 'ch2', name: 'Elara', ownerUserId: 'p2', status: 'Active'),
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/campaigns/c1/characters');

      await tester.tap(find.byKey(const Key('character-ch2')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('character-title')), findsNothing);
      expect(find.text('Player: Usuario Demo'), findsNWidgets(2));

      await tester.tap(find.byKey(const Key('character-ch1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('character-title')), findsOneWidget);
    });

    testWidgets('the DM sees hit points and opens any character sheet', (tester) async {
      final repository = FakeCharactersRepository(
        isDm: true,
        characters: [
          makeCharacterJson(id: 'ch1', name: 'Thorin', status: 'Active'),
          makeCharacterJson(id: 'ch2', name: 'Elara', ownerUserId: 'p2', status: 'Active'),
        ],
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/campaigns/c1/characters',
        role: CampaignRole.dm,
      );

      expect(find.text('HP 20 / 28'), findsNWidgets(2));
      await tester.tap(find.byKey(const Key('character-ch2')));
      await tester.pumpAndSettle();
      expect(find.text('Elara'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('character-title'))).data, 'Elara');
    });

    testWidgets('new character opens the wizard without an owner choice for a player', (
      tester,
    ) async {
      final repository = FakeCharactersRepository();
      await pumpCharactersApp(tester, characters: repository, location: '/campaigns/c1/characters');
      expect(find.text('There are no characters in this campaign yet'), findsOneWidget);
      expect(find.byKey(const Key('characters-more')), findsNothing);

      await tester.tap(find.byKey(const Key('characters-new')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('step-name')), findsOneWidget);
      expect(find.byKey(const Key('wizard-owner')), findsNothing);
      expect(repository.created, isEmpty);
    });

    testWidgets('a DM can still create a quick NPC without an owner', (tester) async {
      final repository = FakeCharactersRepository(isDm: true);
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/campaigns/c1/characters',
        role: CampaignRole.dm,
      );

      await tester.tap(find.byKey(const Key('characters-more')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('characters-quick')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('character-name')), 'Guardia');
      expect(find.text('NPC (no player)'), findsOneWidget);
      await tester.tap(find.byKey(const Key('character-owner')));
      await tester.pumpAndSettle();
      expect(find.text('Yo (por defecto)'), findsNothing);
      expect(find.text('Beto'), findsWidgets);
      await tester.tap(find.text('NPC (no player)').last);
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('character-create-submit')));
      await tester.pumpAndSettle();

      expect(repository.created.single.owner, (userId: null));
      expect(find.byKey(const Key('character-npc-new1')), findsOneWidget);
      expect(find.text('NPC'), findsOneWidget);
    });

    testWidgets('the DM sees the pending request count in the badge', (tester) async {
      final repository = FakeCharactersRepository(
        isDm: true,
        requests: [
          makeChangeRequest(id: 'a'),
          makeChangeRequest(id: 'b'),
        ],
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/campaigns/c1',
        role: CampaignRole.dm,
      );

      expect(
        find.descendant(
          of: find.byKey(const Key('change-requests-badge')),
          matching: find.text('2'),
        ),
        findsOneWidget,
      );
    });
  });
}
