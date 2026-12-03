import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/catalog/catalog_models.dart';
import '../../../core/catalog/catalog_sources.dart';
import '../../../core/catalog/compendium_search.dart';
import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_localizations.dart';

class CompendiumScopeBar extends ConsumerWidget {
  const CompendiumScopeBar({super.key, required this.campaignId});

  final String? campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = CoreLocalizations.of(context);
    final filter = ref.watch(compendiumFilterProvider(campaignId));
    final controller = ref.read(compendiumFilterProvider(campaignId).notifier);
    final all = ref.watch(compendiumSourcesProvider(campaignId)).value ?? const <CatalogSource>[];
    final sources = [
      for (final s in all)
        if (!filter.campaignOnly || s.isBase || (s.enabled ?? true)) s,
    ];
    final selected = sources.any((s) => s.id == filter.source) ? filter.source : null;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InputDecorator(
            key: const Key('compendium-source-field'),
            decoration: InputDecoration(
              labelText: l10n.compendiumSourceLabel,
              isDense: true,
              border: OutlineInputBorder(),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                style: controlTextStyle(context),
                key: const Key('compendium-source'),
                value: selected,
                isExpanded: true,
                isDense: true,
                items: [
                  DropdownMenuItem<String?>(
                    key: const Key('compendium-source-all'),
                    value: null,
                    child: Text(l10n.compendiumSourceAll),
                  ),
                  for (final s in sources)
                    DropdownMenuItem<String?>(
                      key: Key('compendium-source-${s.id}'),
                      value: s.id,
                      child: Text(s.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: controller.setSource,
              ),
            ),
          ),
          if (campaignId != null)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: FilterChip(
                  key: const Key('compendium-campaign-only'),
                  label: Text(l10n.compendiumCampaignOnly),
                  selected: filter.campaignOnly,
                  onSelected: controller.setCampaignOnly,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
