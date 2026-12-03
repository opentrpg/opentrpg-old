import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/catalog/domain/catalog_format.dart' show formatShortfallCp;

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'remaining_screens_fixtures.dart';

void main() {
  setUpAll(loadFontsRemainingScreens);
  group('shop', () {
    test('what is missing is rounded up to the price unit', () {
      expect(formatShortfallCp(26265, 35000), '263 gp');
      expect(formatShortfallCp(137, 250), '1 gp 4 sp');
      expect(formatShortfallCp(3, 7), '3 cp');
      expect(formatShortfallCp(150000, 200000), '1500 gp');
    });
    for (final scale in scalesRemainingScreens) {
      testWidgets('at ${scale}x: the money on top, tonal buy and the expensive dimmed', (
        tester,
      ) async {
        scaleRemainingScreens(tester, scale);
        await pumpRealApp(
          tester,
          location: '/campaigns/c1/shops/s1',
          size: phoneRemainingScreens,
          theme: AppTheme.dark(),
          fakes: shopFakesRemainingScreens(),
        );

        expect(find.text('Rope, hempen (50 feet)'), findsOneWidget);
        expect(find.text('Longsword'), findsOneWidget);
        expect(find.text('Cloak of Protection'), findsOneWidget);

        expect(find.text('You have 8 pp 7 gp 3 sp 5 cp'), findsOneWidget);
        final header = tester.getRect(find.byKey(const Key('shop-money-header')));
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byKey(const Key('shop-money-header'))), header);

        expect(find.byKey(const Key('shop-buy-longsword')), findsOneWidget);
        expect(primaryFilledRemainingScreens(tester), lessThanOrEqualTo(1));
        expect(primaryFilledRemainingScreens(tester), 0);

        final info = tester.widget<Text>(find.byKey(const Key('shop-item-info-longsword')));
        final price = (info.textSpan! as TextSpan).children!.first as TextSpan;
        expect(price.text, '15 gp');
        expect(price.style!.fontFeatures, contains(const FontFeature.tabularFigures()));

        expect(find.byKey(const Key('shop-item-cloak')), findsOneWidget);
        final short = find.byKey(const Key('shop-item-short-cloak'));
        expect(tester.widget<Text>(short).textSpan!.toPlainText(), 'You are missing 263\u00A0gp');
        final shortText = tester.widget<Text>(short);
        final amount = (shortText.textSpan! as TextSpan).children![1] as TextSpan;
        expect(amount.style!.fontFeatures, contains(const FontFeature.tabularFigures()));
        final shortContext = tester.element(short);
        expect(shortText.style!.color, shortContext.tokens.boneMuted);
        expect(shortText.style!.fontSize, Theme.of(shortContext).textTheme.bodySmall!.fontSize);
        expect(
          find.ancestor(
            of: find.byKey(const Key('shop-item-info-cloak')),
            matching: find.byType(Opacity),
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('shop-item-short-potion')), findsNothing);
        expect(
          find.ancestor(
            of: find.byKey(const Key('shop-item-info-potion')),
            matching: find.byType(Opacity),
          ),
          findsNothing,
        );
        expect(tester.takeException(), isNull);
      });
    }
    testWidgets('with two characters it says which one you buy with', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/shops/s1',
        size: phoneRemainingScreens,
        fakes: shopFakesRemainingScreens(
          characters: [
            makeCharacterJson(name: 'Brenna Alzafuego', status: 'Active'),
            makeCharacterJson(id: 'ch2', name: 'Isolda', status: 'Active'),
          ],
        ),
      );
      expect(find.text('You have 8 pp 7 gp 3 sp 5 cp'), findsOneWidget);
      expect(find.text('You buy with '), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const Key('shop-buyer')),
          matching: find.text('Brenna Alzafuego'),
        ),
        findsOneWidget,
      );
      expect(tester.getSize(find.byKey(const Key('shop-buyer'))).height, greaterThanOrEqualTo(48));
      expect(tester.takeException(), isNull);
    });
  });
}
