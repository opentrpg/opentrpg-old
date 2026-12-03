import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/catalog/catalog_models.dart';
import 'package:opentrpg_core/core/catalog/content_original.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/items/data/items_controllers.dart';
import 'package:opentrpg_core/features/items/data/model_parsing.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import 'catalog/data/catalog_controllers.dart' show itemDetailProvider;
import 'catalog/data/catalog_repository.dart';
import 'catalog/data/models.dart' show Dnd5eItemSummary;
import 'catalog/domain/catalog_format.dart' show rarityLabel;
import 'catalog/ui/catalog_link_navigation.dart';
import 'characters/domain/entity_slot_fit.dart' show installedInOf;
import 'dnd5e_item_filters.dart';
import 'dnd5e_routes.dart';
import 'i18n/glossary.dart';
import 'items/dnd5e_item.dart' as dnd5e_item;
import 'items/dnd5e_weight.dart';
import 'items/domain/combat_usable.dart' as combat;
import 'items/item_extras.dart';
import 'items/item_facts.dart';
import 'items/item_modes.dart';
import 'items/ui/attunement_dialog.dart';
import 'items/ui/item_fields_form.dart';
import 'l10n/dnd5e_l10n.dart';
import 'ui/measure_format.dart' show weightAmount;

const dnd5eMaxItemSearchIndexes = 200;

Dnd5eLocalizations get _l => lookupDnd5eLocalizations(deviceLocale());

mixin Dnd5eItemsUi on GameSystemUi {
  @override
  Future<List<CatalogSource>> catalogSources(Ref ref, {String? campaignId}) =>
      ref.watch(catalogRepositoryProvider).sources(campaignId: campaignId);

  @override
  Future<void> openCatalogItem(BuildContext context, String itemId) =>
      context.push(Dnd5eRoutes.item(itemId));

  @override
  void openCatalogLink(BuildContext context, String type, String index) =>
      openDnd5eCatalogLink(context, type, index);

  @override
  List<String> itemSummaryFacts(ItemSummary item) => [
    if (item.rarity != null) rarityLabel(_l, item.rarity),
  ];

  @override
  String itemDisplayName(String name, {String? index, Map<String, dynamic>? raw}) {
    final rawIndex = raw?['index'];
    final key = index ?? (rawIndex is String ? rawIndex : null);
    final magic = glossaryTerm(GlossaryGroup.magicItems, index: key, name: name) != null;
    return elementTerm(
      magic ? GlossaryGroup.magicItems : GlossaryGroup.items,
      name,
      index: key,
      contentLanguage: raw == null ? null : contentLanguageOf(raw),
      original: ContentOriginal.fromJson(raw?['original']),
      capitalize: true,
    );
  }

  @override
  List<ItemSubcategoryFilter> itemSubcategoryFilters(String? category) =>
      dnd5eItemSubcategoryFilters(_l, category);

  @override
  String itemSubcategoryLabel(String subcategory) =>
      localizedTerm(GlossaryGroup.equipmentCategories, subcategory, capitalize: true);

  @override
  List<String> itemSearchIndexes(String search) => [
    ...glossaryIndexesMatching(GlossaryGroup.items, search),
    if (search.trim().length >= 3) ...glossaryIndexesMatching(GlossaryGroup.magicItems, search),
  ].take(dnd5eMaxItemSearchIndexes).toList();

  @override
  Widget itemExtras(EffectiveItem item) => Dnd5eItemExtras(item: item);

  @override
  List<ItemFact> itemFacts(EffectiveItem item) => dnd5eItemFacts(_l, item);

  @override
  ItemModifiersView? itemModifiers(EffectiveItem item) {
    final base = dnd5eItemModifiers(item);
    final effects = jsonStrList(item.system['effects']);
    if (effects.isEmpty) return base;
    return (
      view: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [?base.view, for (final effect in effects) Text(effect)],
      ),
      fields: [...base.fields, 'effects'],
    );
  }

  @override
  FutureProvider<ItemSummary> itemTemplate(String templateId) => itemDetailProvider(templateId);

  @override
  void onItemTemplateChanged(Ref ref, String templateId) =>
      ref.invalidate(itemDetailProvider(templateId));

  @override
  Widget? itemFormSection(ItemFormScope scope) => ItemFieldsForm(
    key: scope.formKey,
    template: scope.template,
    templateMode: scope.templateMode,
  );

  @override
  bool isCombatUsable(EffectiveItem item, {bool hasCharges = false}) =>
      combat.isCombatUsable(item, hasCharges: hasCharges);

  @override
  bool canEquip(EffectiveItem item) => dnd5e_item.canEquip(item);

  @override
  int get maxBoundItems => dnd5e_item.maxAttunedItems;

  @override
  bool requiresBinding(EffectiveItem item) => item.requiresAttunement;

  @override
  bool isBound(CharacterItem item) => item.system['attuned'] == true;

  @override
  List<String> inventoryItemTags(CharacterItem item) => [
    if (activeModeOfEntry(item) case final mode?) _l.itemModeChip(mode.name),
  ];

  @override
  String? itemLock(CharacterItem item) => switch (installedInOf(item)) {
    final entity? => _l.entityInstalledIn(entity),
    null => null,
  };

  @override
  Map<String, Object?> bindingPatch({required bool bound, String? replaceItemId}) => {
    'attuned': bound,
    'replaceAttunedItemId': ?replaceItemId,
  };

  @override
  InventoryLimits inventoryLimits(Inventory inventory) => InventoryLimits(
    carryCapacity: jsonDouble(inventory.system['carryCapacity']),
    boundCount: jsonInt(inventory.system['attunedCount']) ?? inventory.items.where(isBound).length,
  );

  @override
  String formatWeight(double weight) => formatWeightLb(weight);

  @override
  String formatWeightAmount(double weight) => weightAmount(weight);

  @override
  String get builtInSourceLabel => 'SRD';

  @override
  Future<bool> openBinding(BuildContext context, String characterId, CharacterItem item) {
    final container = ProviderScope.containerOf(context, listen: false);
    return attuneWithReplacement(
      context,
      item: item,
      attunedItems: [...?container.read(inventoryControllerProvider(characterId)).value?.items],
      write: (patch) =>
          container.read(inventoryControllerProvider(characterId).notifier).patch(item.id, patch),
    );
  }
}
