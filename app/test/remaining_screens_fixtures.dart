import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';

Future<void> loadFontsRemainingScreens() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

const phoneRemainingScreens = Size(400, 860);
const scalesRemainingScreens = [1.0, 1.3];

void scaleRemainingScreens(WidgetTester tester, double scale) {
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

RenderParagraph paragraphRemainingScreens(WidgetTester tester, Finder finder) =>
    tester.renderObject(
      find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true).first,
    );

int primaryFilledRemainingScreens(WidgetTester tester) {
  var count = 0;
  for (final element in find.byType(FilledButton).evaluate()) {
    final primary = Theme.of(element).filledButtonTheme.style!.backgroundColor!.resolve(const {});
    final material = tester.widget<Material>(
      find.descendant(of: find.byWidget(element.widget), matching: find.byType(Material)).first,
    );
    if (material.color == primary) count++;
  }
  return count;
}

ShopItem shopItemRemainingScreens(
  String id,
  String name,
  String category,
  int price, {
  int? stock = 1,
}) => ShopItem(
  id: id,
  templateId: 't-$id',
  price: price,
  stock: stock,
  effective: dnd5eEffectiveItem(name: name, category: category),
);

AppFakes shopFakesRemainingScreens({int money = 8735, List<Map<String, dynamic>>? characters}) {
  final inventory = FakeInventoryRepository(money: {'ch1': money, 'ch2': 100});
  return AppFakes(
    campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
    characters: FakeCharactersRepository(
      characters: characters ?? [makeCharacterJson(name: 'Brenna Alzafuego', status: 'Active')],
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
            shopItemRemainingScreens('longsword', 'Longsword', 'Weapon', 1500, stock: 4),
            shopItemRemainingScreens(
              'rope',
              'Rope, hempen (50 feet)',
              'AdventuringGear',
              100,
              stock: null,
            ),
            shopItemRemainingScreens('potion', 'Potion of Healing', 'Consumable', 5000, stock: 6),
            shopItemRemainingScreens('cloak', 'Cloak of Protection', 'MagicItem', 35000),
          ],
        ),
      ],
    ),
  );
}
