import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/systems/system_registry.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/characters/ui/character_page.dart';
import 'package:opentrpg_core/features/items/data/campaign_items_repository.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_core/features/items/data/shops_repository.dart';
import 'package:opentrpg_core/features/items/ui/shop_page.dart';
import 'package:opentrpg_core/features/items/ui/transactions_page.dart';
import 'package:opentrpg_core/features/session/data/messages_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' hide Page;

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';
import 'helpers/motion.dart';
import 'helpers/party_fakes.dart';

const swordItems = ItemSummary(id: 't-sword', name: 'Longsword', category: 'Weapon', cost: 1500);
const ropeItems = ItemSummary(id: 't-rope', name: 'Rope', category: 'AdventuringGear', cost: 100);
const ringItems = ItemSummary(
  id: 't-ring',
  name: 'Anillo veloz',
  category: 'MagicItem',
  cost: 5000,
);

FakeCatalogRepository catalogItems() => FakeCatalogRepository(
  itemDetails: {
    't-sword': ItemDetail(
      id: 't-sword',
      name: 'Longsword',
      category: 'Weapon',
      cost: 1500,
      weight: 3,
      damage: ItemDamage(dice: '1d8', type: 'Slashing'),
      properties: ['Versatile'],
    ),
    't-ring': ItemDetail(
      id: 't-ring',
      name: 'Anillo veloz',
      category: 'MagicItem',
      cost: 5000,
      modifiers: [
        ItemModifier(kind: 'AbilityBonus', target: 'dex', value: 2),
        ItemModifier(kind: 'SpeedBonus', value: 10),
      ],
    ),
  },
);

Shop shopItems({
  String id = 's1',
  String name = 'Armería',
  bool isOpen = true,
  int buyback = 50,
  List<ShopItem> items = const [],
}) => Shop(id: id, name: name, isOpen: isOpen, buybackPercent: buyback, items: items);

ShopItem shopItemItems({
  String id = 'si1',
  int priceCp = 500,
  int? stock = 3,
  String name = 'Rope',
}) => ShopItem(
  id: id,
  templateId: 't-rope',
  price: priceCp,
  stock: stock,
  effective: makeEffective(name: name, category: 'AdventuringGear', damageDice: null),
);

Future<void> pumpAppItems(
  WidgetTester tester, {
  required String location,
  required FakeInventoryRepository inventory,
  FakeShopsRepository? shops,
  FakeCampaignItemsRepository? campaignItems,
  FakeCatalogRepository? catalog,
  CampaignRole role = CampaignRole.player,
  List<Map<String, dynamic>>? characters,
  List<GameSystemUi>? systems,
}) async {
  final router = buildTestRouter(
    location: location,
    routes: [
      GoRoute(
        path: '/',
        builder: (_, _) => const Scaffold(body: Text('inicio')),
      ),
      GoRoute(
        path: AppRoutes.campaignShop,
        builder: (_, state) => ShopPage(
          campaignId: state.pathParameters['id']!,
          shopId: state.pathParameters['shopId']!,
          characterId: state.uri.queryParameters['character'],
        ),
      ),
      GoRoute(
        path: AppRoutes.campaignTransactions,
        builder: (_, state) => TransactionsPage(campaignId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: AppRoutes.characterDetail,
        builder: (_, state) => CharacterPage(characterId: state.pathParameters['id']!),
      ),
    ],
  );
  tester.view.physicalSize = const Size(800, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        if (systems == null)
          dnd5eSystemsOverride()
        else
          gameSystemsProvider.overrideWithValue(systems),
        fakeSystemsOverride(),
        messagesRepositoryProvider.overrideWithValue(FakeMessagesRepository()),
        fakeRealtimeOverride(),
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
        campaignsRepositoryProvider.overrideWithValue(
          FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
        ),
        ...fakeCharactersOverrides(
          FakeCharactersRepository(
            characters: characters ?? [makeCharacterJson(status: 'Active')],
            isDm: role.isAtLeastDm,
          ),
        ),
        catalogRepositoryProvider.overrideWithValue(catalog ?? catalogItems()),
        inventoryRepositoryProvider.overrideWithValue(inventory),
        shopsRepositoryProvider.overrideWithValue(
          shops ?? FakeShopsRepository(inventory: inventory, isDm: role.isAtLeastDm),
        ),
        campaignItemsRepositoryProvider.overrideWithValue(
          campaignItems ?? FakeCampaignItemsRepository(srd: [swordItems, ropeItems]),
        ),
      ],
      child: MaterialApp.router(routerConfig: router, builder: reducedMotionBuilder),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapItems(WidgetTester tester, Finder finder) async {
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapVisibleItems(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> openInventoryItems(WidgetTester tester) => openDetailTab(tester, 'tab-inventory');

Future<void> menuItems(WidgetTester tester, String itemId, String action) async {
  await tapItems(tester, find.byKey(Key('inv-menu-$itemId')));
  await tester.tap(find.text(action).last);
  await tester.pumpAndSettle();
}
