import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'remaining_screens_fixtures.dart';

void main() {
  setUpAll(loadFontsRemainingScreens);
  group('long bar titles', () {
    void expectWholeTitle(WidgetTester tester, Key key) {
      final title = paragraphRemainingScreens(tester, find.byKey(key));
      if (tester.widget<Text>(find.byKey(key)).maxLines == 2) {
        expect(title.didExceedMaxLines, isFalse, reason: 'el título se recorta');
      } else {
        expect(
          title.getMaxIntrinsicWidth(double.infinity),
          lessThanOrEqualTo(title.size.width + 1),
          reason: 'el título se recorta en una línea',
        );
      }
      final line = title.getFullHeightForCaret(const TextPosition(offset: 0));
      expect(title.size.height, lessThan(line * 2.5), reason: 'more than two lines');
      expect(
        tester.getRect(find.byKey(key)).bottom,
        lessThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom),
      );
    }

    for (final scale in scalesRemainingScreens) {
      testWidgets('at ${scale}x "Subir de nivel · <name>" goes to two lines', (tester) async {
        scaleRemainingScreens(tester, scale);
        final characters = FakeCharactersRepository(
          characters: [
            makeCharacterJson(
              name: 'Brenna Alzafuego',
              status: 'Active',
              pendingLevelUpTo: 3,
              classes: [
                {'classIndex': 'fighter', 'className': 'Fighter', 'level': 2},
              ],
            )..['choices'] = const <Object>[],
          ],
        );
        characters.levelUpPlans[''] = {
          'characterId': 'ch1',
          'currentLevel': 2,
          'targetLevel': 3,
          'classIndex': 'fighter',
          'classLevel': 3,
          'hitDie': 10,
          'conModifier': 2,
          'classes': [
            {
              'classIndex': 'fighter',
              'name': 'Fighter',
              'allowed': true,
              'reason': null,
              'hitDie': 10,
              'isNew': false,
              'currentLevel': 2,
              'subclassIndex': null,
            },
          ],
          'automaticFeatures': <Object>[],
          'choices': <Object>[],
          'spellcasting': null,
        };
        await pumpRealApp(
          tester,
          location: '/characters/ch1/level-up',
          size: phoneRemainingScreens,
          theme: AppTheme.dark(),
          fakes: AppFakes(
            campaigns: FakeCampaignsRepository(
              campaigns: [makeCampaign(myRole: CampaignRole.player)],
            ),
            characters: characters,
          ),
        );
        expect(find.text('Subir de nivel · Brenna Alzafuego'), findsOneWidget);
        expectWholeTitle(tester, const Key('levelup-title'));
        expect(tester.takeException(), isNull);
      });

      testWidgets('at ${scale}x the shop name goes to two lines', (tester) async {
        scaleRemainingScreens(tester, scale);
        await pumpRealApp(
          tester,
          location: '/campaigns/c1/shops/s1',
          size: phoneRemainingScreens,
          theme: AppTheme.dark(),
          fakes: shopFakesRemainingScreens(),
        );
        expect(find.text('La Forja de Brumahonda'), findsOneWidget);
        expectWholeTitle(tester, const Key('shop-title'));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
