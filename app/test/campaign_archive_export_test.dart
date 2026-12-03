import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/features/campaigns/data/campaign_archive_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/campaign_archive_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  group('exportar desde Ajustes', () {
    testWidgets('el dueño exporta la campaña y guarda el .otrpg', (tester) async {
      final files = FakeFileTransfer();
      final archive = FakeCampaignArchiveRepository(answer: archivePreview());
      await pumpRealApp(
        tester,
        location: '/campaigns/c1',
        overrides: [
          ...files.overrides,
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
        ],
      );
      await openGeneralSection(tester, 'settings');

      final button = find.byKey(const Key('campaign-export'));
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();

      expect(archive.exported, ['c1']);
      expect(files.saved.single.fileName, startsWith('la-mina-perdida-'));
      expect(files.saved.single.fileName, endsWith('.otrpg'));
      expect(find.textContaining('Campaign exported'), findsOneWidget);
    });

    testWidgets('un jugador no puede exportar', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(myRole: CampaignRole.player)],
          ),
        ),
      );
      await openGeneralSection(tester, 'settings');

      expect(find.byKey(const Key('campaign-export')), findsNothing);
    });

    testWidgets('sin conexión el botón está deshabilitado', (tester) async {
      final archive = FakeCampaignArchiveRepository(answer: archivePreview());
      await pumpRealApp(
        tester,
        location: '/campaigns/c1',
        overrides: [
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
          connectivityProvider.overrideWith(OfflineConnectivity.new),
        ],
      );
      await openGeneralSection(tester, 'settings');

      final button = find.byKey(const Key('campaign-export'));
      await tester.ensureVisible(button);
      await tester.tap(button, warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(archive.exported, isEmpty);
    });
  });
}
