import 'package:material_ui/material_ui.dart';

import 'helpers/combat_tabs.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

import 'combat_fixtures.dart' show hpShown;
import 'combat_resin_fixtures.dart';

void main() {
  group('hit point band', () {
    testWidgets('one ± HP button opens Damage, Heal and a signed amount', (tester) async {
      final repo = await resinPump(tester);
      expect(find.byKey(const Key('hp-minus')), findsNothing);
      await openHpSheet(tester);
      expect(
        find.descendant(of: find.byKey(const Key('hp-minus')), matching: find.text('Damage')),
        findsOneWidget,
      );
      expect(
        find.descendant(of: find.byKey(const Key('hp-plus')), matching: find.text('Heal')),
        findsOneWidget,
      );
      expect(find.text('Amount'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('hp-amount')), '5');
      await tester.tap(find.byKey(const Key('hp-minus')));
      await tester.pumpAndSettle();
      expect(repo.damageCalls, [5]);
      expect(hpShown(18, 28), findsOneWidget);
      expect(find.text('+ temp'), findsOneWidget);

      await openHpSheet(tester);
      await tester.enterText(find.byKey(const Key('hp-amount')), '4');
      await tester.tap(find.byKey(const Key('hp-plus')));
      await tester.pumpAndSettle();
      expect(repo.combatPatches.last.hitPointsCurrent, 22);
      expect(hpShown(22, 28), findsOneWidget);

      await openHpSheet(tester);
      await tester.enterText(find.byKey(const Key('hp-amount')), '−7');
      await tester.pump();
      await tester.tap(find.byKey(const Key('hp-apply')));
      await tester.pumpAndSettle();
      expect(repo.damageCalls.last, 7);

      await openHpSheet(tester);
      await tester.enterText(find.byKey(const Key('hp-amount')), '6');
      await tester.tap(find.byKey(const Key('hp-temp')));
      await tester.pumpAndSettle();
      expect(repo.combatPatches.last.temporaryHitPoints, 6);
    });

    testWidgets(
      'the temporary ones go on the hit points line and the bar shares its line with ± HP',
      (tester) async {
        await resinPump(tester);
        Rect rect(String key) => tester.getRect(find.byKey(Key(key)));
        expect(find.text('+3 temp'), findsOneWidget);
        expect(find.text('Temporary HP: 3'), findsNothing);
        final hp = rect('combat-hp');
        final temp = rect('temp-hp');
        expect(temp.left >= hp.right, isTrue);
        expect((hp.center.dy - temp.center.dy).abs(), lessThan(8));
        final band = rect('combat-status');
        final bar = rect('hp-bar');
        expect(bar.top >= hp.bottom, isTrue);
        expect(bar.width, greaterThan(band.width / 2));
        final meter =
            tester
                    .widget<CustomPaint>(
                      find.descendant(
                        of: find.byKey(const Key('hp-bar')),
                        matching: find.byType(CustomPaint),
                      ),
                    )
                    .painter!
                as HpMeterPainter;
        expect(meter.filled, HpMeter.filledBoxes(20, 28));
        expect(rect('hp-adjust').left >= bar.right, isTrue);
        expect(find.text('No states'), findsOneWidget);
        expect(
          find.descendant(of: find.byKey(const Key('states-add')), matching: find.text('State')),
          findsOneWidget,
        );
      },
    );

    testWidgets('without temporary ones a discreet "+ temp" is shown to add them', (tester) async {
      SharedPreferences.setMockInitialValues({'character.ch1.mainView': 'combat'});
      final prefs = await SharedPreferences.getInstance();
      final repo = FakeCharactersRepository(
        characters: [
          makeCharacterJson(status: 'Active', temporaryHitPoints: 0, combat: makeCombatJson()),
        ],
      );
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        size: const Size(400, 860),
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(myRole: CampaignRole.player)],
          ),
          characters: repo,
        ),
        overrides: [localPreferencesProvider.overrideWithValue(prefs)],
      );
      expect(find.text('+0 temp'), findsNothing);
      final add = find.byKey(const Key('temp-hp-add'));
      final text = tester.widget<Text>(add);
      expect(text.data, '+ temp');
      final theme = Theme.of(tester.element(add));
      expect(text.style?.color, theme.extension<AppTokens>()!.boneMuted);
      expect(text.style?.fontSize, theme.textTheme.labelLarge?.fontSize);
      expect(find.bySemanticsLabel('Add temporary HP'), findsOneWidget);
      expect(find.byTooltip('Add temporary HP'), findsOneWidget);

      await tester.tap(find.byKey(const Key('temp-hp')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('number-field')), '4');
      await tester.tap(find.byKey(const Key('number-confirm')));
      await tester.pumpAndSettle();
      expect(repo.combatPatches.last.temporaryHitPoints, 4);
      expect(find.text('+4 temp'), findsOneWidget);
    });

    testWidgets('at 1.3x on 400 dp nothing overflows or is cut', (tester) async {
      await tester.runAsync(resinLoadFonts);
      await resinPump(tester, scale: 1.3, theme: AppTheme.dark());
      expect(tester.takeException(), isNull);
      for (final label in ['± HP', 'State', 'No states', '+3 temp', ' / 28']) {
        final text = find.descendant(
          of: find.byKey(const Key('combat-status')),
          matching: find.text(label),
        );
        expect(resinFullyShown(tester, text), isTrue, reason: label);
      }
      for (final section in ['actions', 'spells', 'resources', 'status', 'more']) {
        final tab = find.descendant(
          of: find.byKey(Key('combat-tab-$section')),
          matching: find.byType(Text),
        );
        expect(resinFullyShown(tester, tab), isTrue, reason: section);
      }
      for (final key in ['hp-adjust', 'states-add', 'temp-hp']) {
        expect(tester.getSize(find.byKey(Key(key))).height, greaterThanOrEqualTo(48), reason: key);
      }
    });
  });
}
