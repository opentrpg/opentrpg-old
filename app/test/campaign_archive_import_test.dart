import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/features/campaigns/data/campaign_archive_repository.dart';

import 'helpers/app_pump.dart';
import 'helpers/campaign_archive_helpers.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

void main() {
  group('import from Home', () {
    testWidgets('picks the file, shows the preview, imports and opens Assign characters', (
      tester,
    ) async {
      final files = FakeFileTransfer(picked: (path: '/tmp/mina.otrpg', name: 'mina.otrpg'));
      final campaigns = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      final characters = FakeCharactersRepository(
        isDm: true,
        characters: [
          importedCharacterJson('i1', 'Guerrera'),
          importedCharacterJson('i2', 'Tejedora'),
        ],
      );
      final archive = FakeCampaignArchiveRepository(
        answer: archivePreview(),
        onImport: () {
          campaigns.campaigns.add(makeCampaign(id: 'c9', name: 'La Mina Perdida'));
          return 'c9';
        },
      );
      await pumpRealApp(
        tester,
        location: '/',
        fakes: AppFakes(campaigns: campaigns, characters: characters),
        overrides: [
          ...files.overrides,
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
        ],
      );

      await tester.tap(find.byKey(const Key('campaigns-import')));
      await tester.pumpAndSettle();
      expect(files.pickedExtensions.single, isNull);
      expect(find.byKey(const Key('campaign-import-preview')), findsOneWidget);

      await tester.tap(find.byKey(const Key('campaign-import-confirm')));
      await tester.pumpAndSettle();

      expect(archive.imported.single, (path: '/tmp/mina.otrpg', allowMissingPacks: true));
      expect(find.text('Assign characters'), findsOneWidget);
      expect(find.text('Guerrera'), findsOneWidget);
      expect(find.text('Previously played by Ana'), findsNWidgets(2));
    });

    testWidgets('cancelling the preview imports nothing', (tester) async {
      final files = FakeFileTransfer(picked: (path: '/tmp/mina.otrpg', name: 'mina.otrpg'));
      final archive = FakeCampaignArchiveRepository(answer: archivePreview());
      await pumpRealApp(
        tester,
        location: '/',
        overrides: [
          ...files.overrides,
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
        ],
      );

      await tester.tap(find.byKey(const Key('campaigns-import')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();

      expect(archive.previewed, ['/tmp/mina.otrpg']);
      expect(archive.imported, isEmpty);
    });

    testWidgets('offline it cannot import', (tester) async {
      final archive = FakeCampaignArchiveRepository(answer: archivePreview());
      await pumpRealApp(
        tester,
        location: '/',
        overrides: [
          campaignArchiveRepositoryProvider.overrideWithValue(archive),
          connectivityProvider.overrideWith(OfflineConnectivity.new),
        ],
      );

      final button = tester.widget<IconButton>(find.byKey(const Key('campaigns-import')));
      expect(button.onPressed, isNull);
      expect(find.byTooltip('You need a connection'), findsWidgets);
    });
  });
}
