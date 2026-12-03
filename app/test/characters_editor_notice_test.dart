import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('sheet editor', () {
    testWidgets('the approval notice is shown to a player with an active character', (
      tester,
    ) async {
      final repository = FakeCharactersRepository(
        characters: [makeCharacterJson(status: 'Active')],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1/edit');

      expect(find.byKey(const Key('editor-name')), findsOneWidget);
      expect(find.text(characterApprovalNotice), findsOneWidget);
    });

    testWidgets('the approval notice does not appear for the DM', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [makeCharacterJson(status: 'Active')],
        isDm: true,
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/characters/ch1/edit',
        role: CampaignRole.dm,
      );

      expect(find.byKey(const Key('editor-name')), findsOneWidget);
      expect(find.text(characterApprovalNotice), findsNothing);
    });

    testWidgets('the approval notice does not appear for the owner', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [makeCharacterJson(status: 'Active')],
        isDm: true,
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/characters/ch1/edit',
        role: CampaignRole.owner,
      );

      expect(find.text(characterApprovalNotice), findsNothing);
    });

    testWidgets('saving on an active character shows the send to DM flow', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [makeCharacterJson(status: 'Active')],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await tester.tap(find.byKey(const Key('character-edit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('editor-name')), 'Thorin II');
      await tester.tap(find.byKey(const Key('editor-save')));
      await tester.pumpAndSettle();

      expect(find.text('Enviado al DM para aprobación'), findsOneWidget);
      expect(repository.patches.single.toJson(), {'name': 'Thorin II'});
      expect(tester.widget<Text>(find.byKey(const Key('character-title'))).data, 'Thorin');
      expect(find.text('Thorin II'), findsNothing);
      expect(find.text('1 solicitud pendiente'), findsOneWidget);
    });

    testWidgets('the DM saves directly and the sheet updates', (tester) async {
      final repository = FakeCharactersRepository(
        isDm: true,
        characters: [makeCharacterJson(status: 'Active', ownerUserId: 'p2')],
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/characters/ch1',
        role: CampaignRole.dm,
      );

      await tester.tap(find.byKey(const Key('character-edit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('editor-name')), 'Thorin II');
      await tester.tap(find.byKey(const Key('editor-save')));
      await tester.pumpAndSettle();

      expect(find.text('Hoja guardada.'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('character-title'))).data, 'Thorin II');
      expect(find.text('Thorin'), findsNothing);
    });

    testWidgets('without changes nothing is sent', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await tester.tap(find.byKey(const Key('character-edit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('editor-save')));
      await tester.pumpAndSettle();

      expect(repository.patches, isEmpty);
      expect(find.text('No hay cambios que guardar.'), findsOneWidget);
    });

    testWidgets('validates the name and the base scores', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await tester.tap(find.byKey(const Key('character-edit')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('editor-name')), '');
      await tester.enterText(find.byKey(const Key('base-str')), '31');
      await tester.tap(find.byKey(const Key('editor-save')));
      await tester.pumpAndSettle();

      expect(find.text('Introduce un nombre'), findsOneWidget);
      expect(find.text('1 a 30'), findsOneWidget);
      expect(repository.patches, isEmpty);
    });
  });
}
