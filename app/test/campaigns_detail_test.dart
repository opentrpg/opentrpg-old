import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/campaigns_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  group('detalle: resumen', () {
    testWidgets('un Player no ve Editar, Transferir ni Eliminar, pero sí Salir', (tester) async {
      await pumpCampaignDetail(
        tester,
        FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      );

      expect(find.text('Una aventura para niveles 1 a 3.'), findsOneWidget);
      expect(find.text('Edit'), findsNothing);
      expect(find.text('Transfer ownership'), findsNothing);
      expect(find.text('Delete campaign'), findsNothing);
      expect(find.text('Leave the campaign'), findsOneWidget);
    });

    testWidgets('un DM puede editar pero no transferir ni eliminar', (tester) async {
      await pumpCampaignDetail(
        tester,
        FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.dm)]),
      );

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Transfer ownership'), findsNothing);
      expect(find.text('Delete campaign'), findsNothing);
      expect(find.text('Leave the campaign'), findsOneWidget);
    });

    testWidgets('el Owner ve Transferir y Eliminar y no Salir', (tester) async {
      await pumpCampaignDetail(tester, FakeCampaignsRepository(campaigns: [makeCampaign()]));

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Transfer ownership'), findsOneWidget);
      expect(find.text('Delete campaign'), findsOneWidget);
      expect(find.text('Leave the campaign'), findsNothing);
    });

    testWidgets('editar guarda el nuevo nombre y descripción', (tester) async {
      final repository = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      await pumpCampaignDetail(tester, repository);

      await tester.tap(find.byKey(const Key('campaign-edit')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('campaign-system'))).data,
        'Game system: Dungeons & Dragons 5e (SRD 5.1)',
      );
      expect(find.byKey(const Key('campaign-system-select')), findsNothing);
      await tester.enterText(find.byKey(const Key('campaign-name')), 'Mina Recuperada');
      await tester.tap(find.byKey(const Key('campaign-form-submit')));
      await tester.pumpAndSettle();

      expect(repository.campaigns.single.name, 'Mina Recuperada');
      expect(find.text('Campaign updated.'), findsOneWidget);
    });

    testWidgets('transferir propiedad conserva el rol elegido', (tester) async {
      final repository = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      await pumpCampaignDetail(tester, repository);

      await tester.tap(find.byKey(const Key('campaign-transfer')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transfer-role')).first);
      await tester.tap(find.text('Player'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('transfer-submit')));
      await tester.pumpAndSettle();

      final campaign = repository.campaigns.single;
      expect(campaign.ownerId, 'p2');
      expect(campaign.myRole, CampaignRole.player);
      expect(campaign.members.firstWhere((m) => m.userId == 'u1').role, CampaignRole.player);
      expect(find.text('Transfer ownership'), findsNothing);
    });

    testWidgets('salir de la campaña pide confirmación y vuelve al inicio', (tester) async {
      final repository = FakeCampaignsRepository(
        campaigns: [makeCampaign(myRole: CampaignRole.player)],
      );
      final router = await pumpCampaignDetail(tester, repository);

      await tester.tap(find.byKey(const Key('campaign-leave')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(repository.campaigns, hasLength(1));

      await tester.tap(find.byKey(const Key('campaign-leave')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();

      expect(repository.campaigns, isEmpty);
      expect(locationOf(router), '/');
    });

    testWidgets('eliminar la campaña pide confirmación', (tester) async {
      final repository = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      final router = await pumpCampaignDetail(tester, repository);

      await tester.tap(find.byKey(const Key('campaign-delete')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();

      expect(repository.campaigns, isEmpty);
      expect(locationOf(router), '/');
    });

    testWidgets('un 403 se muestra en español', (tester) async {
      final repository = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      await pumpCampaignDetail(tester, repository);

      repository.error = dioError(403);
      await tester.tap(find.byKey(const Key('campaign-edit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('campaign-form-submit')));
      await tester.pumpAndSettle();

      expect(find.text('You do not have permission to do that in this campaign.'), findsOneWidget);
    });
  });
}
