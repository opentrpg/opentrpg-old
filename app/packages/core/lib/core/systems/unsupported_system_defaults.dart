import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable, ProviderOrFamily;
import 'package:go_router/go_router.dart';

import '../../features/items/data/models.dart';
import '../../l10n/core_l10n.dart';
import '../catalog/catalog_models.dart';
import '../characters/change_detail.dart';
import '../characters/models.dart';
import '../realtime/realtime_events.dart';
import '../theme/icons.dart';
import '../ui/app_message.dart';
import '../ui/breakdown.dart';
import 'game_system_ui.dart';

final _noTableCharacters = Provider<List<TableCharacter>>((ref) => const []);

final _noItemTemplate = FutureProvider.family<ItemSummary, String>(
  (ref, templateId) => throw StateError('Template $templateId not available'),
);

mixin UnsupportedSystemDefaults on GameSystemUi {
  @override
  List<SystemAttribution> get attributions => const [];

  @override
  List<RouteBase> routes(GlobalKey<NavigatorState> rootNavigatorKey) => const [];

  @override
  Widget? pendingActionsCard(BuildContext context, CharacterDetail character) => null;

  @override
  String? pendingActionRoute(CharacterDetail character) => null;

  @override
  List<Widget> sessionCards(BuildContext context, CharacterDetail character) => const [];

  @override
  bool isDown(CharacterDetail character) => false;

  @override
  Widget characterAccent(CharacterDetail character, {required Widget child}) => child;

  @override
  Widget? characterHeadline(CharacterDetail character, {bool compact = false}) => null;

  @override
  List<Widget> characterBadges(CharacterDetail character) => const [];

  @override
  List<Widget> characterActions(
    BuildContext context,
    CharacterDetail character, {
    required bool isDm,
  }) => const [];

  @override
  Widget? notesFacts(CharacterDetail character) => null;

  @override
  Widget? sheetEditorSection(SheetEditorScope scope) => null;

  @override
  Future<void> openCreationWizard(
    BuildContext context,
    String campaignId, {
    String? ownerUserId,
  }) async {
    showAppMessage(context, context.l10n.unsupportedSystemNotice(id));
  }

  @override
  Future<List<CatalogSource>> catalogSources(Ref ref, {String? campaignId}) async => const [];

  @override
  Future<void> openCatalogItem(BuildContext context, String itemId) async {
    showAppMessage(context, context.l10n.unsupportedSystemNotice(id));
  }

  @override
  void openCatalogLink(BuildContext context, String type, String index) {}

  @override
  List<String> itemSummaryFacts(ItemSummary item) => const [];

  @override
  String itemDisplayName(String name, {String? index, Map<String, dynamic>? raw}) => name;

  @override
  String itemSubcategoryLabel(String subcategory) => subcategory;

  @override
  List<String> itemSearchIndexes(String search) => const [];

  @override
  List<ItemSubcategoryFilter> itemSubcategoryFilters(String? category) => const [];

  @override
  Widget itemExtras(EffectiveItem item) => const SizedBox.shrink();

  @override
  List<String> inventoryItemTags(CharacterItem item) => const [];

  @override
  ItemModifiersView? itemModifiers(EffectiveItem item) => null;

  @override
  FutureProvider<ItemSummary> itemTemplate(String templateId) => _noItemTemplate(templateId);

  @override
  void onItemTemplateChanged(Ref ref, String templateId) {}

  @override
  Widget? itemFormSection(ItemFormScope scope) => null;

  @override
  bool isCombatUsable(EffectiveItem item, {bool hasCharges = false}) =>
      hasCharges || item.isConsumable;

  @override
  bool canEquip(EffectiveItem item) => !item.isConsumable;

  @override
  int get maxBoundItems => 0;

  @override
  bool requiresBinding(EffectiveItem item) => false;

  @override
  bool isBound(CharacterItem item) => false;

  @override
  Map<String, Object?> bindingPatch({required bool bound, String? replaceItemId}) => const {};

  @override
  InventoryLimits inventoryLimits(Inventory inventory) => const InventoryLimits();

  @override
  String get builtInSourceLabel => '';

  @override
  Future<bool> openBinding(BuildContext context, String characterId, CharacterItem item) async =>
      false;

  @override
  Widget mapTable(BuildContext context, String campaignId, {required Widget table}) => table;

  @override
  Widget? campaignRulesSection(String campaignId) => null;

  @override
  ProviderListenable<List<TableCharacter>> tableCharacters(String campaignId) => _noTableCharacters;

  @override
  List<ProviderOrFamily> tableProviders(String campaignId) => const [];

  @override
  String rosterSubtitle(CharacterSummary summary) => '';

  @override
  String? rosterStatus(CharacterSummary summary) => null;

  @override
  ChangeDetail? describeChangeRequest(ChangeRequest request) => null;

  @override
  String? staleScope(String campaignId) => null;

  @override
  String formatMoney(int minorUnits) => '$minorUnits';

  @override
  String formatPrice(int minorUnits) => '$minorUnits';

  @override
  String formatShortfall(int missing, int price) => formatMoney(missing);

  @override
  String moneyInputText(int minorUnits) => '$minorUnits';

  @override
  int? parseMoney(String text, {bool allowNegative = false}) {
    final value = int.tryParse(text.trim());
    if (value == null || (!allowNegative && value < 0)) return null;
    return value;
  }

  @override
  AppIcons? breakdownIcon(BreakdownPart part) => null;

  @override
  void onRealtimeEvent(Ref ref, UnknownCampaignEvent event) {}

  @override
  Future<CampaignEventNotice?> playerNotice(
    UnknownCampaignEvent event, {
    required Future<CharacterDetail?> Function(String characterId) ownCharacter,
  }) async => null;
}
