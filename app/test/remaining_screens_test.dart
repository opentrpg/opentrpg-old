// Phase 43: the screens the redesign had not reviewed (shop, character wizard,
// compendium details, empty states, long bar titles, session badges and the
// inventory chips), at 400 dp with the bundled fonts, at 1.0 and 1.3x.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';

/// Loads the bundled faces instead of the square test font, so the widths
/// are the real ones.
Future<void> _loadFonts() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

const _phone = Size(400, 860);
const _scales = [1.0, 1.3];

void _scale(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

RenderParagraph _paragraph(WidgetTester tester, Finder finder) => tester.renderObject(
  find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true).first,
);

/// Filled buttons painted in the primary resin (tonal ones are not counted).
int _primaryFilled(WidgetTester tester) {
  var count = 0;
  for (final element in find.byType(FilledButton).evaluate()) {
    final primary = Theme.of(element).colorScheme.primary;
    final material = tester.widget<Material>(
      find.descendant(of: find.byWidget(element.widget), matching: find.byType(Material)).first,
    );
    if (material.color == primary) count++;
  }
  return count;
}

ShopItem _shopItem(String id, String name, String category, int price, {int? stock = 1}) =>
    ShopItem(
      id: id,
      templateId: 't-$id',
      priceCp: price,
      stock: stock,
      effective: dnd5eEffectiveItem(name: name, category: category),
    );

AppFakes _shopFakes({int money = 8735, List<Map<String, dynamic>>? characters}) {
  final inventory = FakeInventoryRepository(money: {'ch1': money, 'ch2': 100});
  return AppFakes(
    campaigns: FakeCampaignsRepository(
      campaigns: [makeCampaign(myRole: CampaignRole.player)],
    ),
    characters: FakeCharactersRepository(
      characters:
          characters ?? [makeCharacterJson(name: 'Brenna Alzafuego', status: 'Active')],
    ),
    inventory: inventory,
    shops: FakeShopsRepository(
      inventory: inventory,
      shops: [
        Shop(
          id: 's1',
          name: 'La Forja de Brumahonda',
          description: 'Armas, armaduras y algún que otro capricho arcano.',
          isOpen: true,
          buybackPercent: 50,
          items: [
            _shopItem('longsword', 'Longsword', 'Weapon', 1500, stock: 4),
            _shopItem('rope', 'Rope, hempen (50 feet)', 'AdventuringGear', 100, stock: null),
            _shopItem('potion', 'Potion of Healing', 'Consumable', 5000, stock: 6),
            _shopItem('cloak', 'Cloak of Protection', 'MagicItem', 35000),
          ],
        ),
      ],
    ),
  );
}

void main() {
  setUpAll(_loadFonts);

  group('tienda', () {
    for (final scale in _scales) {
      testWidgets('a ${scale}x: el dinero arriba, comprar tonal y lo caro atenuado', (
        tester,
      ) async {
        _scale(tester, scale);
        await pumpRealApp(
          tester,
          location: '/campaigns/c1/shops/s1',
          size: _phone,
          theme: AppTheme.dark(),
          fakes: _shopFakes(),
        );

        // The header with the buyer's money, before any purchase.
        expect(find.text('Tienes 8 ppt 7 po 3 pp 5 pc'), findsOneWidget);
        final header = tester.getRect(find.byKey(const Key('shop-money-header')));
        // It stays put when the list scrolls.
        await tester.drag(find.byType(ListView), const Offset(0, -300));
        await tester.pumpAndSettle();
        expect(tester.getRect(find.byKey(const Key('shop-money-header'))), header);

        // No row has a primary filled button: "Comprar" is tonal.
        expect(find.byKey(const Key('shop-buy-longsword')), findsOneWidget);
        expect(_primaryFilled(tester), lessThanOrEqualTo(1));
        expect(_primaryFilled(tester), 0);

        // The price goes in tabular figures.
        final info = tester.widget<Text>(find.byKey(const Key('shop-item-info-longsword')));
        final price = (info.textSpan! as TextSpan).children!.first as TextSpan;
        expect(price.text, '15 po');
        expect(price.style!.fontFeatures, contains(const FontFeature.tabularFigures()));

        // What the buyer cannot pay for is dimmed, with the reason, and kept.
        expect(find.byKey(const Key('shop-item-cloak')), findsOneWidget);
        expect(
          find.text('No te alcanza: te faltan 26 ppt 2 po 6 pp 5 pc'),
          findsOneWidget,
        );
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

    testWidgets('con dos personajes dice con cuál compras', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/shops/s1',
        size: _phone,
        fakes: _shopFakes(
          characters: [
            makeCharacterJson(name: 'Brenna Alzafuego', status: 'Active'),
            makeCharacterJson(id: 'ch2', name: 'Isolda', status: 'Active'),
          ],
        ),
      );
      expect(find.text('Tienes 8 ppt 7 po 3 pp 5 pc'), findsOneWidget);
      expect(find.text('Compras con Brenna Alzafuego'), findsOneWidget);
    });
  });
}
