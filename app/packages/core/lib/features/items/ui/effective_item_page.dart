import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/system_registry.dart';
import '../../../core/ui/detail_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import '../domain/items_format.dart';
import 'override_badge.dart';

export 'override_badge.dart';

Future<void> openInventoryItemDetail(
  BuildContext context,
  CharacterItem item, {
  String? campaignId,
}) => Navigator.of(context).push<void>(
  MaterialPageRoute(
    builder: (_) => EffectiveItemPage(
      campaignId: campaignId,
      effective: item.effective,
      overrides: item.overrides,
      isCustom: item.isCustom,
      extraFacts: [
        (context.l10n.itemsQuantity, '${item.quantity}'),
        (
          context.l10n.effectiveItemCharges,
          item.charges == null ? null : '${item.charges}/${item.chargesMax ?? item.charges}',
        ),
        (context.l10n.effectiveItemNotes, item.notes),
      ],
    ),
  ),
);

class EffectiveItemPage extends ConsumerWidget {
  const EffectiveItemPage({
    super.key,
    this.campaignId,
    required this.effective,
    this.overrides = const ItemOverrides(),
    this.isCustom = false,
    this.extraFacts = const [],
  });

  final String? campaignId;
  final EffectiveItem effective;

  final ItemOverrides overrides;
  final bool isCustom;

  final List<(String, String?)> extraFacts;

  bool _marked(List<String> fields) => fields.any(overrides.definedFields.contains);

  Widget _row(String label, String? value, List<String> fields) {
    if (value == null || value.isEmpty) return const SizedBox.shrink();
    final marked = _marked(fields);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: FactRow(label, value)),
        if (marked)
          Padding(
            padding: const EdgeInsets.only(top: 3),
            child: KeyedSubtree(
              key: Key('override-mark-${fields.first}'),
              child: const OverrideBadge(),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final id = campaignId;
    final system = id == null
        ? ref.watch(defaultGameSystemUiProvider)
        : ref.watch(campaignSystemUiProvider(id));
    final i = effective;
    final modifiers = system.itemModifiers(i);
    final modifiersView = modifiers?.view;
    final theme = Theme.of(context);
    final shownName = system.itemDisplayName(i.name, raw: i.raw);
    return Scaffold(
      appBar: AppBar(title: Text(shownName, key: const Key('effective-title'))),
      body: DetailList(
        children: [
          if (shownName != i.name)
            Text(
              i.name,
              key: const Key('effective-original-name'),
              style: theme.textTheme.bodyMedium?.copyWith(
                fontStyle: FontStyle.italic,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  [
                    itemCategoryLabel(i.category, l),
                    if (i.subcategory case final sub?) system.itemSubcategoryLabel(sub),
                  ].where((e) => e.isNotEmpty).join(' · '),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              if (_marked(const ['category', 'name']))
                KeyedSubtree(key: const Key('override-mark-name'), child: const OverrideBadge()),
            ],
          ),
          if (isCustom || !overrides.isEmpty) ...[
            const SizedBox(height: 4),
            Text(
              overrides.isEmpty ? l.effectiveItemCustomNote : l.effectiveItemOverriddenNote,
              key: const Key('effective-note'),
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 8),
          for (final (label, value) in extraFacts) FactRow(label, value),
          for (final fact in system.itemFacts(i)) _row(fact.label, fact.value, fact.fields),
          if (modifiersView != null || i.effects.isNotEmpty) ...[
            Row(
              children: [
                Expanded(child: SectionTitle(l.effectiveItemEffects)),
                if (modifiers != null && _marked(modifiers.fields))
                  KeyedSubtree(
                    key: Key('override-mark-${modifiers.fields.first}'),
                    child: const OverrideBadge(),
                  ),
                if (_marked(const ['effects']))
                  KeyedSubtree(
                    key: const Key('override-mark-effects'),
                    child: const OverrideBadge(),
                  ),
              ],
            ),
            ?modifiersView,
            Paragraphs(i.effects),
          ],
          if (i.description.isNotEmpty) ...[
            Row(
              children: [
                Expanded(child: SectionTitle(l.effectiveItemDescription)),
                if (_marked(const ['description']))
                  KeyedSubtree(
                    key: const Key('override-mark-description'),
                    child: const OverrideBadge(),
                  ),
              ],
            ),
            Paragraphs(i.description),
          ],
        ],
      ),
    );
  }
}
