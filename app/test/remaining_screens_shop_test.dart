import 'package:flutter/material.dart';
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
      expect(formatShortfallCp(26265, 35000), '263 po');
      expect(formatShortfallCp(137, 250), '1 po 4 pp');
      expect(formatShortfallCp(3, 7), '3 pc');
      expect(formatShortfallCp(150000, 200000), '1500 po');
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

        expect(find.text('Cuerda de cáñamo (50 pies)'), findsOneWidget);
        expect(find.text('Espada larga'), findsOneWidget);
        expect(find.text('Capa de protección'), findsOneWidget);

        expect(find.text('You have 8 ppt 7 po 3 pp 5 pc'), findsOneWidget);
        final header = tester.getRect(find.byKey(const Key('shop-money-header')));
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byKey(const Key('shop-money-header'))), header);

        expect(find.byKey(const Key('shop-buy-longsword')), findsOneWidget);
        expect(primaryFilledRemainingScreens(tester), lessThanOrEqualTo(1));
        expect(primaryFilledRemainingScreens(tester), 0);

        final info = tester.widget<Text>(find.byKey(const Key('shop-item-info-longsword')));
        final price = (info.textSpan! as TextSpan).children!.first as TextSpan;
        expect(price.text, '15 po');
        expect(price.style!.fontFeatures, contains(const FontFeature.tabularFigures()));

        expect(find.byKey(const Key('shop-item-cloak')), findsOneWidget);
        final short = find.byKey(const Key('shop-item-short-cloak'));
        expect(tester.widget<Text>(short).textSpan!.toPlainText(), 'You are missing 263\u00A0po');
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
      expect(find.text('You have 8 ppt 7 po 3 pp 5 pc'), findsOneWidget);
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
