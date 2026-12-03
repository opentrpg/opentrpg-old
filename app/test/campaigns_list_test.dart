import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/systems/domain/game_system.dart';

import 'helpers/campaigns_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  group('lista de campañas', () {
    testWidgets('muestra el nombre y qué haces en cada campaña', (tester) async {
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

    testWidgets('sin campañas muestra el estado vacío', (tester) async {
      await pumpCampaignList(tester, FakeCampaignsRepository());

      expect(find.text('You have no campaigns yet'), findsOneWidget);
    });

    testWidgets('crear una campaña la añade a la lista', (tester) async {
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

    testWidgets('crear muestra el único sistema sin selector y lo envía', (tester) async {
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

    testWidgets('con dos sistemas aparece el selector y se envía el elegido', (tester) async {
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

    testWidgets('el diálogo exige un nombre', (tester) async {
      final repository = FakeCampaignsRepository();
      await pumpCampaignList(tester, repository);

      await tester.tap(find.text('New campaign'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('campaign-form-submit')));
      await tester.pumpAndSettle();

      expect(find.text('Enter a name'), findsOneWidget);
      expect(repository.campaigns, isEmpty);
    });

    testWidgets('un error de red muestra el mensaje y permite reintentar', (tester) async {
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
