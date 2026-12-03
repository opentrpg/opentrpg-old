import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/systems/domain/game_system.dart';

import 'helpers/campaigns_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  group('campaign list', () {
    testWidgets('shows the name and what you do in each campaign', (tester) async {
      await pumpCampaignList(
        tester,
        FakeCampaignsRepository(
          campaigns: [
            makeCampaign(id: 'c1', name: 'La Mina Perdida'),
            makeCampaign(id: 'c2', name: 'Tormenta de Reyes', myRole: CampaignRole.player),
          ],
        ),
      );

      expect(find.text('La Mina Perdida'), findsOneWidget);
      expect(find.text('Tormenta de Reyes'), findsOneWidget);
      expect(find.textContaining('You run it · '), findsOneWidget);
      expect(find.textContaining('Player'), findsOneWidget);
    });

    testWidgets('without campaigns it shows the empty state', (tester) async {
      await pumpCampaignList(tester, FakeCampaignsRepository());

      expect(find.text('You have no campaigns yet'), findsOneWidget);
    });

    testWidgets('creating a campaign adds it to the list', (tester) async {
      final repository = FakeCampaignsRepository();
      await pumpCampaignList(tester, repository);

      await tester.tap(find.text('New campaign'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('campaign-name')), 'Nueva Aventura');
      await tester.enterText(find.byKey(const Key('campaign-description')), 'Una descripción');
      await tester.tap(find.byKey(const Key('campaign-form-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Nueva Aventura'), findsOneWidget);
      expect(find.text('You have no campaigns yet'), findsNothing);
      expect(find.text('Campaign created.'), findsOneWidget);
      expect(repository.campaigns.single.description, 'Una descripción');
    });

    testWidgets('creating shows the only system without a picker and sends it', (tester) async {
      final repository = FakeCampaignsRepository();
      await pumpCampaignList(tester, repository);

      await tester.tap(find.text('New campaign'));
      await tester.pumpAndSettle();

      expect(
        tester.widget<Text>(find.byKey(const Key('campaign-system'))).data,
        'Game system: Dungeons & Dragons 5e (SRD 5.1)',
      );
      expect(find.byKey(const Key('campaign-system-select')), findsNothing);

      await tester.enterText(find.byKey(const Key('campaign-name')), 'Nueva Aventura');
      await tester.tap(find.byKey(const Key('campaign-form-submit')));
      await tester.pumpAndSettle();

      expect(repository.createdSystemIds, ['dnd5e']);
      expect(repository.campaigns.single.systemId, 'dnd5e');
    });

    testWidgets('with two systems the picker appears and the chosen one is sent', (tester) async {
      final repository = FakeCampaignsRepository();
      await pumpCampaignList(
        tester,
        repository,
        systems: const [
          dnd5eGameSystem,
          GameSystem(id: 'otro-sistema', name: 'Otro sistema', version: '1.0'),
        ],
      );

      await tester.tap(find.text('New campaign'));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('campaign-system')), findsNothing);
      expect(find.byKey(const Key('campaign-system-select')), findsOneWidget);
      expect(find.text('Dungeons & Dragons 5e (SRD 5.1)'), findsOneWidget);

      await tester.tap(find.byKey(const Key('campaign-system-select')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Otro sistema').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('campaign-name')), 'Otra Aventura');
      await tester.tap(find.byKey(const Key('campaign-form-submit')));
      await tester.pumpAndSettle();

      expect(repository.createdSystemIds, ['otro-sistema']);
    });

    testWidgets('the dialog requires a name', (tester) async {
      final repository = FakeCampaignsRepository();
      await pumpCampaignList(tester, repository);

      await tester.tap(find.text('New campaign'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('campaign-form-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a name'), findsOneWidget);
      expect(repository.campaigns, isEmpty);
    });

    testWidgets('a network error shows the message and allows retrying', (tester) async {
      final repository = FakeCampaignsRepository()..error = dioError(null);
      await pumpCampaignList(tester, repository);

      expect(find.text('Could not connect to the server. Check your connection.'), findsOneWidget);

      repository.error = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(find.text('You have no campaigns yet'), findsOneWidget);
    });
  });
}
