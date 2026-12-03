import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/ui/breakdown.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/items/data/models.dart';

final _noTemplate = FutureProvider.family<ItemSummary, String>(
  (ref, templateId) => throw StateError('No template $templateId'),
);

mixin StressItems on GameSystemUi {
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
  List<ItemFact> itemFacts(EffectiveItem item) => const [];

  @override
  ItemModifiersView? itemModifiers(EffectiveItem item) => null;

  @override
  FutureProvider<ItemSummary> itemTemplate(String templateId) => _noTemplate(templateId);

  @override
  void onItemTemplateChanged(Ref ref, String templateId) {}

  @override
  Widget? itemFormSection(ItemFormScope scope) => null;

  @override
  bool isCombatUsable(EffectiveItem item, {bool hasCharges = false}) => hasCharges;

  @override
  bool canEquip(EffectiveItem item) => true;

  @override
  int get maxBoundItems => 0;

  @override
  bool requiresBinding(EffectiveItem item) => false;

  @override
  bool isBound(CharacterItem item) => false;

  @override
  String? itemLock(CharacterItem item) => null;

  @override
  Map<String, Object?> bindingPatch({required bool bound, String? replaceItemId}) => const {};

  @override
  InventoryLimits inventoryLimits(Inventory inventory) => const InventoryLimits();

  @override
  String formatWeight(double weight) =>
      weight == weight.roundToDouble() ? '${weight.toInt()}' : '$weight';

  @override
  String formatWeightAmount(double weight) => formatWeight(weight);

  @override
  String get builtInSourceLabel => 'Base';

  @override
  Future<bool> openBinding(BuildContext context, String characterId, CharacterItem item) async =>
      false;

  @override
  String formatMoney(int minorUnits) => '$minorUnits';

  @override
  List<String> moneyBreakdown(int minorUnits) => const [];

  @override
  String formatPrice(int minorUnits) => '$minorUnits';

  @override
  String formatShortfall(int missing, int price) => '$missing';

  @override
  String get moneyInputUnit => '';

  @override
  String moneyInputText(int minorUnits) => '$minorUnits';

  @override
  int? parseMoney(String text, {bool allowNegative = false}) => int.tryParse(text.trim());

  @override
  AppIcons? breakdownIcon(BreakdownPart part) => null;
}
