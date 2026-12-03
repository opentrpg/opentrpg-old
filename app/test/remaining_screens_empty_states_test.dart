import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';
import 'remaining_screens_fixtures.dart';

void main() {
  setUpAll(loadFontsRemainingScreens);
  group('empty states', () {
    for (final scale in scalesRemainingScreens) {
      testWidgets(
        'at ${scale}x Home without campaigns explains what to do and offers the actions',
        (tester) async {
          scaleRemainingScreens(tester, scale);
          await pumpRealApp(
            tester,
            location: '/',
            size: phoneRemainingScreens,
            theme: AppTheme.dark(),
            fakes: AppFakes(campaigns: FakeCampaignsRepository(campaigns: [])),
          );
          final empty = find.byKey(const Key('campaigns-empty'));
          expect(empty, findsOneWidget);
          expect(find.text('You have no campaigns yet'), findsOneWidget);
          expect(find.textContaining('If your DM invites you, you will see it here.'), findsOneWidget);
          expect(
            find.descendant(of: empty, matching: find.byKey(const Key('campaigns-new'))),
            findsOneWidget,
          );
          expect(
            find.descendant(of: empty, matching: find.byKey(const Key('campaigns-empty-import'))),
            findsOneWidget,
          );
          expect(find.text('Import campaign'), findsOneWidget);
          expect(find.byType(FloatingActionButton), findsNothing);
          expect(primaryFilledRemainingScreens(tester), 1);
          expect(tester.takeException(), isNull);
        },
      );

      testWidgets('at ${scale}x the empty inventory says how to fill it and carries the action', (
        tester,
      ) async {
        scaleRemainingScreens(tester, scale);
        await pumpRealApp(
          tester,
          location: '/characters/ch1',
          size: phoneRemainingScreens,
          theme: AppTheme.dark(),
          fakes: shopFakesRemainingScreens(),
        );
        await openDetailTab(tester, 'tab-inventory');
        final empty = find.byKey(const Key('inventory-empty'));
        expect(empty, findsOneWidget);
        expect(find.text('The backpack is empty'), findsOneWidget);
        expect(
          find.descendant(of: empty, matching: find.byKey(const Key('inventory-add'))),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
