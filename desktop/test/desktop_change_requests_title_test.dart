import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/fakes.dart';

Future<void> _open(WidgetTester tester, CampaignRole role) => pumpRealApp(
  tester,
  location: '/campaigns/c1/change-requests',
  size: const Size(1400, 900),
  desktop: true,
  fakes: AppFakes(campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)])),
);

String _tab(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('desktop-tab-label-0'))).data!;

Finder _title(String text) =>
    find.descendant(of: find.byType(AppBar), matching: find.text(text));

void main() {
  testWidgets('for the DM the tab and the screen both say To approve', (tester) async {
    await _open(tester, CampaignRole.dm);

    expect(_tab(tester), 'To approve');
    expect(_title('To approve'), findsOneWidget);
  });

  testWidgets('for a player the tab and the screen both say Change requests', (tester) async {
    await _open(tester, CampaignRole.player);

    expect(_tab(tester), 'Change requests');
    expect(_title('Change requests'), findsOneWidget);
  });
}
