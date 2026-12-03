import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';
import 'helpers/session_fakes.dart';
import 'remaining_screens_fixtures.dart';

void main() {
  setUpAll(loadFontsRemainingScreens);
  group('sessions', () {
    for (final dark in [true, false]) {
      testWidgets(
        'the "Done" badge is neutral, neither gold nor brown (${dark ? 'dark' : 'light'})',
        (tester) async {
          final theme = dark ? AppTheme.dark() : AppTheme.light();
          await pumpRealApp(
            tester,
            location: '/campaigns/c1/general/sessions',
            size: phoneRemainingScreens,
            theme: theme,
            fakes: AppFakes(
              campaigns: FakeCampaignsRepository(
                campaigns: [makeCampaign(myRole: CampaignRole.player)],
              ),
              sessions: FakeSessionsRepository(
                sessions: [
                  makeSession(
                    id: 's10',
                    number: 10,
                    title: 'Las campanas bajo el agua',
                    status: SessionStatus.done,
                    startsAt: DateTime.utc(2026, 9, 19, 16),
                  ),
                ],
              ),
            ),
          );
          final badge = find.byKey(const Key('session-status-done')).first;
          await tester.ensureVisible(badge);
          await tester.pumpAndSettle();
          final tokens = tester.element(badge).tokens;
          final decoration = tester.widget<Container>(badge).decoration! as BoxDecoration;
          expect(decoration.color, tokens.stoneRaised);
          expect(
            decoration.color,
            isNot(Theme.of(tester.element(badge)).colorScheme.secondaryContainer),
          );
          final label = tester.widget<Text>(
            find.descendant(of: badge, matching: find.text('Done')),
          );
          expect(label.style!.color, tokens.boneMuted);
          expect(label.style!.color, isNot(tokens.oldGold));
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
