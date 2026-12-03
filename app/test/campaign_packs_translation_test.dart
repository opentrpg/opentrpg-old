import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/content_packs/domain/campaign_content_pack.dart';

import 'helpers/app_pump.dart';
import 'helpers/content_pack_fakes.dart';
import 'helpers/fakes.dart';
import 'pack_translation_report_fixtures.dart';

List<CampaignContentPack> get _packs => [
  for (final json in campaignPacksJson)
    CampaignContentPack.fromJson(Map<String, dynamic>.from(json)),
];

class _ServerPacks extends FakeCampaignContentPacksRepository {
  @override
  Future<List<CampaignContentPack>> list(String campaignId) async => _packs;
}

void main() {
  test('translation packs go right after the packs they translate', () {
    final translation = _packs.singleWhere((p) => p.id == 'nidus-es');
    expect((translation.isTranslation, translation.language), (true, 'es'));
    expect(translation.translates, ['nidus']);
    expect(campaignPacksInOrder(_packs).map((p) => p.id), [
      'srd',
      'srd-es-sample',
      'nidus',
      'nidus-es',
    ]);
  });

  testWidgets('the campaign list shows them in that order, marked, with their targets', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/general/settings',
      fakes: AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.owner)]),
        contentPacks: _ServerPacks(),
      ),
    );

    double top(String id) => tester.getTopLeft(find.byKey(Key('campaign-pack-$id'))).dy;
    expect(top('srd') < top('srd-es-sample'), isTrue);
    expect(top('srd-es-sample') < top('nidus'), isTrue);
    expect(top('nidus') < top('nidus-es'), isTrue);
    expect(find.byKey(const Key('campaign-pack-translation-nidus-es')), findsOneWidget);
    expect(find.byKey(const Key('campaign-pack-translation-nidus')), findsNothing);
    expect(find.text('Translation · es'), findsNWidgets(2));
    expect(find.textContaining('Translates: Nidus Sample'), findsOneWidget);
    expect(find.textContaining('Translates: SRD 5.1'), findsOneWidget);
    expect(find.textContaining('Requires: Nidus Sample'), findsNothing);
  });
}
