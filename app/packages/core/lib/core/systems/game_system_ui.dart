import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable, ProviderOrFamily;
import 'package:go_router/go_router.dart';

import '../../features/dice/domain/dice_expression.dart';
import '../../features/items/data/models.dart';
import '../catalog/catalog_models.dart';
import '../characters/change_detail.dart';
import '../characters/models.dart';
import '../realtime/realtime_events.dart';
import '../theme/icons.dart';
import '../ui/breakdown.dart';

import 'system_ui_types.dart';

export 'system_ui_types.dart';

abstract class GameSystemUi {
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

  Widget? pendingActionsCard(BuildContext context, CharacterDetail character);

  String? pendingActionRoute(CharacterDetail character);

  List<Widget> sessionCards(BuildContext context, CharacterDetail character);

  bool isDown(CharacterDetail character);

  Widget characterAccent(CharacterDetail character, {required Widget child});

  Widget? characterHeadline(CharacterDetail character, {bool compact = false});

  List<Widget> characterBadges(CharacterDetail character);

  List<Widget> characterActions(
    BuildContext context,
    CharacterDetail character, {
    required bool isDm,
  }) => const [];

  Widget? notesFacts(CharacterDetail character);

  Widget? sheetEditorSection(SheetEditorScope scope);

  Widget? heightWeightRoller(HeightWeightScope scope);

  Future<void> openCreationWizard(BuildContext context, String campaignId, {String? ownerUserId});

  List<CompendiumTab> compendiumTabs();

  Future<List<CatalogSource>> catalogSources(Ref ref, {String? campaignId});

  Future<void> openCatalogItem(BuildContext context, String itemId);

  List<String> itemSummaryFacts(ItemSummary item);

  String itemDisplayName(String name, {String? index, Map<String, dynamic>? raw}) => name;

  String itemSubcategoryLabel(String subcategory) => subcategory;

  List<String> itemSearchIndexes(String search) => const [];

  List<ItemSubcategoryFilter> itemSubcategoryFilters(String? category) => const [];

  List<({String value, String label})> get itemRarities => const [];

  Widget itemExtras(EffectiveItem item);

  List<ItemFact> itemFacts(EffectiveItem item);

  ItemModifiersView? itemModifiers(EffectiveItem item);

  FutureProvider<ItemSummary> itemTemplate(String templateId);

  void onItemTemplateChanged(Ref ref, String templateId);

  Widget? itemFormSection(ItemFormScope scope);

  bool isCombatUsable(EffectiveItem item, {bool hasCharges = false});

  bool canEquip(EffectiveItem item);

  int get maxAttunedItems;

  bool requiresAttunement(EffectiveItem item);

  Future<bool> openAttunement(BuildContext context, String characterId, CharacterItem item);

  Widget partyPanel(BuildContext context, String campaignId, {PartyColumnsBuilder? columns});

  Widget mapTable(BuildContext context, String campaignId, {required Widget table}) => table;

  Widget? campaignRulesSection(String campaignId);

  ProviderListenable<List<TableCharacter>> tableCharacters(String campaignId);

  ProviderListenable<Map<String, PartyHitPoints>>? partyHitPoints(String campaignId) => null;

  List<ProviderOrFamily> tableProviders(String campaignId);

  String rosterSubtitle(CharacterSummary summary);

  String? rosterStatus(CharacterSummary summary);

  ChangeDetail? describeChangeRequest(ChangeRequest request);

  String? staleScope(String campaignId);

  SystemAccent? get sampleAccent;

  RollClass classifyRoll(DiceResult result);

  String formatMoney(int minorUnits);

  String formatPrice(int minorUnits);

  String formatShortfall(int missing, int price) => formatMoney(missing);

  String get moneyInputUnit;

  String moneyInputText(int minorUnits);

  int? parseMoney(String text, {bool allowNegative = false});

  AppIcons? breakdownIcon(BreakdownPart part);

  void onRealtimeEvent(Ref ref, UnknownCampaignEvent event);

  Future<CampaignEventNotice?> playerNotice(
    UnknownCampaignEvent event, {
    required Future<CharacterDetail?> Function(String characterId) ownCharacter,
  });
}
