import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable, ProviderOrFamily;
import 'package:go_router/go_router.dart';

import '../../features/items/data/models.dart';
import '../catalog/catalog_models.dart';
import '../characters/change_detail.dart';
import '../characters/models.dart';
import '../realtime/character_delta.dart';
import '../realtime/realtime_events.dart';
import '../theme/icons.dart';
import '../ui/breakdown.dart';

import 'game_system_capabilities.dart';
import 'game_system_sounds.dart';
import 'pending_item.dart';
import 'system_ui_types.dart';
import 'table_delivery.dart';

export 'game_system_capabilities.dart';
export 'game_system_sounds.dart';
export 'pending_item.dart';
export 'system_ui_types.dart';
export 'table_delivery.dart';

abstract class GameSystemUi with GameSystemCapabilities, GameSystemSounds {
  const GameSystemUi();

  String get id;

  String get name;

  List<SystemAttribution> get attributions;

  List<RouteBase> routes(GlobalKey<NavigatorState> rootNavigatorKey);

  Widget combatView(
    BuildContext context,
    CharacterDetail character, {
    required bool canEdit,
    bool isDm = false,
    bool inSession = false,
    Widget? scrollingHeader,
  });

  List<SheetTab> detailTabs(CharacterDetail character, {required bool canEdit, bool isDm = false});

  List<PendingItem> pendingItems(Ref ref, CharacterDetail character);

  List<TableDelivery> tableDeliveries(Ref ref, String campaignId) => const [];

  List<Widget> sessionCards(BuildContext context, CharacterDetail character);

  bool isDown(CharacterDetail character);

  Widget? characterHeadline(CharacterDetail character, {bool compact = false});

  List<Widget> characterBadges(CharacterDetail character);

  List<Widget> characterActions(
    BuildContext context,
    CharacterDetail character, {
    required bool isDm,
  });

  Widget? notesFacts(CharacterDetail character);

  Widget? sheetEditorSection(SheetEditorScope scope);

  Future<void> openCreationWizard(BuildContext context, String campaignId, {String? ownerUserId});

  List<CompendiumTab> compendiumTabs();

  Future<List<CatalogSource>> catalogSources(Ref ref, {String? campaignId});

  Future<void> openCatalogItem(BuildContext context, String itemId);

  void openCatalogLink(BuildContext context, String type, String index);

  List<String> itemSummaryFacts(ItemSummary item);

  String itemDisplayName(String name, {String? index, Map<String, dynamic>? raw});

  String itemSubcategoryLabel(String subcategory);

  List<String> itemSearchIndexes(String search);

  List<ItemSubcategoryFilter> itemSubcategoryFilters(String? category);

  Widget itemExtras(EffectiveItem item);

  List<ItemFact> itemFacts(EffectiveItem item);

  ItemModifiersView? itemModifiers(EffectiveItem item);

  FutureProvider<ItemSummary> itemTemplate(String templateId);

  void onItemTemplateChanged(Ref ref, String templateId);

  Widget? itemFormSection(ItemFormScope scope);

  bool isCombatUsable(EffectiveItem item, {bool hasCharges = false});

  bool canEquip(EffectiveItem item);

  int get maxBoundItems;

  bool requiresBinding(EffectiveItem item);

  bool isBound(CharacterItem item);

  List<String> inventoryItemTags(CharacterItem item);

  Map<String, Object?> bindingPatch({required bool bound, String? replaceItemId});

  InventoryLimits inventoryLimits(Inventory inventory);

  String formatWeight(double weight);

  String formatWeightAmount(double weight);

  String get builtInSourceLabel;

  Future<bool> openBinding(BuildContext context, String characterId, CharacterItem item);

  Widget partyPanel(BuildContext context, String campaignId, {PartyColumnsBuilder? columns});

  Widget mapTable(BuildContext context, String campaignId, {required Widget table});

  Widget? campaignRulesSection(String campaignId);

  ProviderListenable<List<TableCharacter>> tableCharacters(String campaignId);

  List<ProviderOrFamily> tableProviders(String campaignId);

  String rosterSubtitle(CharacterSummary summary);

  String? rosterStatus(CharacterSummary summary);

  String characterClassLevel(CharacterSummary summary);

  ChangeDetail? describeChangeRequest(ChangeRequest request);

  String? staleScope(String campaignId);

  String formatMoney(int minorUnits);

  List<String> moneyBreakdown(int minorUnits);

  String formatPrice(int minorUnits);

  String formatShortfall(int missing, int price);

  String get moneyInputUnit;

  String moneyInputText(int minorUnits);

  int? parseMoney(String text, {bool allowNegative = false});

  AppIcons? breakdownIcon(BreakdownPart part);

  void onRealtimeEvent(Ref ref, UnknownCampaignEvent event);

  void onRealtimeRefresh(Ref ref, String campaignId) {}

  CharacterDeltaPatch? get deltaPatch => null;

  Future<CampaignEventNotice?> playerNotice(
    UnknownCampaignEvent event, {
    required Future<CharacterDetail?> Function(String characterId) ownCharacter,
    required ProviderReader read,
  });
}
