import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'remaining_screens_fixtures.dart';

void main() {
  setUpAll(loadFontsRemainingScreens);
  group('inventory', () {
    for (final scale in scalesRemainingScreens) {
      testWidgets('at ${scale}x "Sintonizado" does not wrap on its own', (tester) async {
        scaleRemainingScreens(tester, scale);
        final inventory = FakeInventoryRepository(
          items: {
            'ch1': [
              makeCharacterItem(
                id: 'cloak',
                templateId: 't-cloak',
                equipped: true,
                attuned: true,
                effective: dnd5eEffectiveItem(
                  name: 'Cloak of Protection',
                  category: 'MagicItem',
                  rarity: 'Uncommon',
                  requiresAttunement: true,
                ),
              ),
            ],
          },
          money: {'ch1': 8735},
        );
        await pumpRealApp(
          tester,
          location: '/characters/ch1',
          size: phoneRemainingScreens,
          theme: AppTheme.dark(),
          fakes: AppFakes(
            campaigns: FakeCampaignsRepository(
              campaigns: [makeCampaign(myRole: CampaignRole.player)],
            ),
            characters: FakeCharactersRepository(
              characters: [makeCharacterJson(name: 'Brenna Alzafuego', status: 'Active')],
            ),
            inventory: inventory,
          ),
        );
        await openDetailTab(tester, 'tab-inventory');
        final row = find.byKey(const Key('inv-item-cloak'));
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        final equipped = tester.getRect(find.descendant(of: row, matching: find.text('Equipado')));
        final attuned = tester.getRect(
          find.descendant(of: row, matching: find.text('Sintonizado')),
        );
        expect(attuned.center.dy, closeTo(equipped.center.dy, 1));
        expect(attuned.left, greaterThan(equipped.right));
        final qty = tester.widget<Text>(find.byKey(const Key('inv-qty-cloak')));
        expect(qty.data, '×1');
        final style = paragraphRemainingScreens(
          tester,
          find.byKey(const Key('inv-qty-cloak')),
        ).text.style!;
        expect(style.fontFamily, isNot(contains('Cinzel')));
        expect(style.fontFamily, contains('Atkinson'));
        expect(style.fontFeatures, contains(const FontFeature.tabularFigures()));
        expect(tester.takeException(), isNull);
      });
    }
  });
}
