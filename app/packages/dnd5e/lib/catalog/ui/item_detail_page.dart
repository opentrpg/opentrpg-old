import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:opentrpg_core/core/ui/source_chip.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../i18n/glossary.dart';
import '../../items/item_facts.dart' show dnd5eModeFacts;
import '../../l10n/dnd5e_l10n.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart' hide Page;
import '../domain/catalog_format.dart';
import 'detail_widgets.dart';
import '../../ui/measure_format.dart';

class ItemDetailPage extends ConsumerWidget {
  const ItemDetailPage({super.key, required this.id});

  final String id;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final item = ref.watch(itemDetailProvider(id));
    return Scaffold(
      appBar: AppBar(title: Text(item.value?.displayName ?? l.catalogItemTitle)),
      body: CatalogAsyncBody<ItemDetail>(
        value: item,
        onRetry: () => ref.invalidate(itemDetailProvider(id)),
        builder: (i) => DetailList(
          children: [
            OriginalName(shown: i.displayName, original: i.originalName),
            Align(alignment: Alignment.centerLeft, child: SourceChip(i.source)),
            ProvenanceLine(i.provenance),
            Text(
              _kind(i),
              key: const Key('item-kind'),
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 8),
            FactGrid([
              (l.catalogItemRarity, i.rarity == null ? null : rarityLabel(l, i.rarity)),
              if (i.requiresAttunement) (l.catalogItemAttunement, l.catalogItemAttunementRequired),
              (l.catalogItemCost, i.cost == null ? null : formatCostCp(i.cost)),
              (l.catalogItemWeight, formatWeightLb(i.weight)),
              (l.catalogDamage, _damage(i.damage)),
              (
                l.catalogItemVersatile,
                i.damage?.versatileDice == null ? null : spacedDice(i.damage!.versatileDice!),
              ),
              (l.catalogRange, _range(l, i)),
              (l.catalogArmorClass, _armorClass(l, i.armor)),
              (l.catalogItemMinimumStrength, i.armor?.strengthMinimum?.toString()),
              if (i.armor?.stealthDisadvantage ?? false)
                (l.catalogItemStealth, l.catalogItemDisadvantage),
            ]),
            FactRow(
              l.catalogItemProperties,
              i.properties
                  .map((p) => localizedTerm(GlossaryGroup.weaponProperties, p, capitalize: true))
                  .join(', '),
            ),
            if (i.isTool) FactRow(l.catalogType, l.catalogItemTool),
            if (i.isAmmunition) FactRow(l.catalogType, l.catalogItemAmmunition),
            if (i.firearmMisfire != null) ...[
              FactRow(
                l.catalogItemReload,
                i.firearmReload == null ? null : l.catalogItemReloadShots(i.firearmReload!),
              ),
              FactRow(l.catalogItemMisfire, l.catalogItemMisfireRange(i.firearmMisfire!)),
            ],
            RichFactRow(l.catalogItemSpecial, i.special),
            for (final fact in dnd5eModeFacts(l, i.system)) FactRow(fact.label, fact.value),
            if (i.properties.isNotEmpty) _PropertyTexts(properties: i.properties),
            if (i.modifiers.isNotEmpty || i.effects.isNotEmpty) ...[
              SectionHeader.flush(l.catalogItemEffects),
              ModifierLines(i.modifiers),
              for (final effect in i.effects) Text(effect),
            ],
            if (i.description.isNotEmpty) ...[
              SectionHeader.flush(l.catalogDescription),
              Paragraphs(i.description),
              OriginalText(shown: i.description, original: i.original, field: 'description'),
            ],
          ],
        ),
      ),
    );
  }

  static String _kind(ItemDetail i) {
    final category = itemCategoryLabel(i.category);
    final sub = i.subcategory == null
        ? null
        : localizedTerm(GlossaryGroup.equipmentCategories, i.subcategory!, capitalize: true);
    if (sub != null && sub.startsWith('Objeto ')) return sub;
    return [category, ?sub].where((e) => e.isNotEmpty).join(' · ');
  }

  static String? _damage(ItemDamage? damage) {
    if (damage == null) return null;
    return damageWithTypeLabel(damage.dice, damage.type);
  }

  static String? _range(Dnd5eLocalizations l, ItemDetail i) {
    final normal = i.rangeNormal;
    if (normal == null) return null;
    final long = i.rangeLong;
    return formatFeetRange(normal, long);
  }

  static String? _armorClass(Dnd5eLocalizations l, ItemArmor? armor) {
    final base = armor?.baseAc;
    if (armor == null || base == null) return null;
    if (armor.addDexModifier != true) return '$base';
    final max = armor.maxDexBonus;
    return max == null ? l.catalogItemArmorDex(base) : l.catalogItemArmorDexMax(base, max);
  }
}

class _PropertyTexts extends ConsumerWidget {
  const _PropertyTexts({required this.properties});

  final List<String> properties;

  static String _key(String value) => value.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(referenceProvider(ReferenceKinds.weaponProperties)).value;
    if (entries == null || entries.isEmpty) return const SizedBox.shrink();
    final byKey = {
      for (final e in entries.values) ...{_key(e.index): e, _key(e.name): e},
    };
    final described = [
      for (final p in properties)
        if (byKey[_key(p)] case final entry? when entry.description.isNotEmpty) entry,
    ];
    if (described.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final e in described)
          ExpandableEntry(
            key: Key('item-property-${e.index}'),
            title: localizedTerm(
              GlossaryGroup.weaponProperties,
              e.name,
              index: e.index,
              capitalize: true,
            ),
            description: e.description,
          ),
      ],
    );
  }
}
