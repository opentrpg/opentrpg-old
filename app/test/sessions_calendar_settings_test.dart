import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/fakes.dart';
import 'sessions_fixtures.dart';

void main() {
  group('calendar settings', () {
    testWidgets('the DM changes the time zone and the reminders', (tester) async {
      final campaigns = FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.dm)]);
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1/general/settings',
        role: CampaignRole.dm,
        campaigns: campaigns,
      );

      expect(find.textContaining('Time zone: Madrid (UTC+'), findsOneWidget);
      await tapSettle(tester, find.byKey(const Key('campaign-calendar-settings')));
      expect(find.byKey(const Key('settings-offset-1440')), findsOneWidget);
      expect(find.byKey(const Key('settings-offset-120')), findsOneWidget);

      await tester.tap(
        find.descendant(
          of: find.byKey(const Key('settings-offset-1440')),
          matching: find.byIcon(Icons.clear),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('settings-offset-amount')), '3');
      await tester.tap(find.byKey(const Key('settings-offset-add')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('settings-offset-unit')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('minutes').last);
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('settings-offset-amount')), '45');
      await tester.tap(find.byKey(const Key('settings-offset-add')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('settings-zone-custom')), 'Asia/Tokyo');
      await tester.tap(find.byKey(const Key('settings-save')));
      await tester.pumpAndSettle();

      final saved = campaigns.campaigns.single;
      expect(saved.timeZoneId, 'Asia/Tokyo');
      expect(saved.reminderOffsetsMinutes, [180, 120, 45]);
      expect(find.text('Time zone: Tokyo (UTC+9)'), findsOneWidget);
    });

    testWidgets('an unknown zone is rejected before sending', (tester) async {
      final campaigns = FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.dm)]);
      await pumpSessionsApp(
        tester,
        location: '/campaigns/c1/general/settings',
        role: CampaignRole.dm,
        campaigns: campaigns,
      );

      await tapSettle(tester, find.byKey(const Key('campaign-calendar-settings')));
      await tester.enterText(find.byKey(const Key('settings-zone-custom')), 'Marte/Olympus');
      await tester.tap(find.byKey(const Key('settings-save')));
      await tester.pumpAndSettle();

      expect(find.textContaining('Unrecognized zone'), findsOneWidget);
      expect(campaigns.campaigns.single.timeZoneId, 'Europe/Madrid');
    });

    testWidgets('a player sees the zone but not the settings button', (tester) async {
      await pumpSessionsApp(tester, location: '/campaigns/c1/general/settings');

      expect(find.byKey(const Key('campaign-calendar-info')), findsOneWidget);
      expect(find.byKey(const Key('campaign-calendar-settings')), findsNothing);
    });
  });
}
