import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;
import 'package:opentrpg_core/core/ui/source_chip.dart' show NameWithSource;

import '../../dnd5e_routes.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart';
import '../domain/catalog_format.dart';
import 'compendium_lists.dart';
import 'detail_widgets.dart' show compendiumSubtitle;
import 'roll_table_widgets.dart';

class CompendiumTablesTab extends ConsumerWidget {
  const CompendiumTablesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    return CompendiumLocalList<RollTable>(
      value: ref.watch(rollTablesProvider(null)),
      onRetry: () => ref.invalidate(rollTablesProvider(null)),
      nameOf: (t) => '${t.name} ${t.original?.name ?? ''}',
      sourceOf: (t) => t.source,
      emptyText: l.catalogCompendiumNoTables,
      itemBuilder: (context, t) => ListTile(
        key: Key('roll-table-${t.key}'),
        title: NameWithSource(t.name, t.source),
        subtitle: Text(['1${t.dice}', l.catalogCompendiumEntryCount(t.entries.length)].join(' · ')),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.of(context)
                .push(MaterialPageRoute<void>(builder: (_) => RollTablePage(table: t))),
      ),
    );
  }
}

class CompendiumRulesTab extends ConsumerStatefulWidget {
  const CompendiumRulesTab({super.key});

  @override
  ConsumerState<CompendiumRulesTab> createState() => _CompendiumRulesTabState();
}

class _CompendiumRulesTabState extends ConsumerState<CompendiumRulesTab> {
  String? _category;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final (page, campaign) = compendiumScopeOf(context, ref);
    final search = ref.watch(compendiumSearchProvider(page)).trim();
    final rules = ref.watch(rulesProvider(campaign));
    final categories = {
      for (final r in rules.value ?? const <RuleSummary>[])
        if (r.category.isNotEmpty) r.category,
    }.toList()..sort((a, b) => ruleCategoryLabel(l, a).compareTo(ruleCategoryLabel(l, b)));
    final category = categories.contains(_category) ? _category : null;
    final shown = search.isEmpty
        ? rulesProvider(campaign)
        : ruleSearchProvider((campaignId: campaign, search: search, category: category));
    return Column(
      children: [
        if (categories.length > 1)
          CompendiumFilterBar(
            children: [
              DropdownButtonFormField<String?>(
                style: controlTextStyle(context),
                key: const Key('filter-rule-category'),
                initialValue: category,
                isExpanded: true,
                decoration: compendiumFilterDecoration.copyWith(
                  labelText: l.catalogCompendiumCategory,
                ),
                items: [
                  DropdownMenuItem<String?>(value: null, child: Text(l.catalogAllFeminine)),
                  for (final c in categories)
                    DropdownMenuItem<String?>(value: c, child: Text(ruleCategoryLabel(l, c))),
                ],
                onChanged: (value) => setState(() => _category = value),
              ),
            ],
          ),
        Expanded(
          child: CompendiumLocalList<RuleSummary>(
            value: ref
                .watch(shown)
                .whenData(
                  (list) => [
                    for (final r in list)
                      if (category == null || r.category == category) r,
                  ],
                ),
            onRetry: () => ref.invalidate(shown),
            sourceOf: (r) => r.source,
            emptyText: l.catalogCompendiumNoRules,
            itemBuilder: (context, r) => ListTile(
              key: Key('rule-${r.index}'),
              title: NameWithSource(r.title, r.source),
              subtitle: compendiumSubtitle(
                shown: r.title,
                original: r.originalTitle,
                facts: [if (r.category.isNotEmpty) ruleCategoryLabel(l, r.category), ...r.tags],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Dnd5eRoutes.rule(r.index)),
            ),
          ),
        ),
      ],
    );
  }
}
