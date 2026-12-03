import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/theme/components.dart' show controlTextStyle;
import 'package:opentrpg_core/core/ui/source_chip.dart';

import '../../dnd5e_routes.dart';
import '../../i18n/glossary.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../../ui/spell_category.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart';
import '../domain/catalog_format.dart';
import 'compendium_lists.dart';
import 'detail_widgets.dart' show compendiumSubtitle;

class CompendiumSpellsTab extends ConsumerWidget {
  const CompendiumSpellsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final (page, campaign) = compendiumScopeOf(context, ref);
    final filters = ref.watch(spellFiltersProvider(page));
    final filtersController = ref.read(spellFiltersProvider(page).notifier);
    final classes = ref.watch(classesProvider(campaign)).value ?? const <ClassSummary>[];
    final casters = classes.where((c) => c.isSpellcaster).toList();
    final classOptions = casters.isEmpty ? classes : casters;
    final tags =
        ref.watch(referenceProvider(ReferenceKinds.spellTags)).value?.values.toList() ??
        const <ReferenceEntry>[];

    return Column(
      children: [
        CompendiumFilterBar(
          children: [
            DropdownButtonFormField<int?>(
              style: controlTextStyle(context),
              key: const Key('filter-spell-level'),
              initialValue: filters.level,
              isExpanded: true,
              decoration: compendiumFilterDecoration.copyWith(labelText: l.catalogLevel),
              items: [
                DropdownMenuItem<int?>(value: null, child: Text(l.catalogAllMasculine)),
                for (var level = 0; level <= 9; level++)
                  DropdownMenuItem<int?>(value: level, child: Text(spellLevelLabel(l, level))),
              ],
              onChanged: filtersController.setLevel,
            ),
            DropdownButtonFormField<String?>(
              style: controlTextStyle(context),
              key: const Key('filter-spell-class'),
              initialValue: filters.classIndex,
              isExpanded: true,
              decoration: compendiumFilterDecoration.copyWith(labelText: l.catalogClass),
              items: [
                DropdownMenuItem<String?>(value: null, child: Text(l.catalogAllFeminine)),
                for (final c in classOptions)
                  DropdownMenuItem<String?>(value: c.index, child: Text(c.displayName)),
              ],
              onChanged: filtersController.setClass,
            ),
            if (tags.isNotEmpty)
              DropdownButtonFormField<String?>(
                style: controlTextStyle(context),
                key: const Key('filter-spell-tag'),
                initialValue: filters.tag,
                isExpanded: true,
                decoration: compendiumFilterDecoration.copyWith(labelText: l.catalogCompendiumTag),
                items: [
                  DropdownMenuItem<String?>(value: null, child: Text(l.catalogAllFeminine)),
                  for (final t in tags)
                    DropdownMenuItem<String?>(value: t.index, child: Text(t.name)),
                ],
                onChanged: filtersController.setTag,
              ),
          ],
        ),
        Expanded(
          child: CompendiumPagedList<SpellSummary>(
            listKey: const Key('spell-list'),
            value: ref.watch(spellsControllerProvider(page)),
            onRetry: () => ref.invalidate(spellsControllerProvider(page)),
            loadMore: ref.read(spellsControllerProvider(page).notifier).loadMore,
            emptyText: l.catalogCompendiumNoSpells,
            itemBuilder: (context, spell) => ListTile(
              key: Key('spell-${spell.index}'),
              leading: SpellCategory.fromApi(spell.category) == null
                  ? null
                  : SpellCategoryIcon(spell.category),
              title: NameWithSource(spell.name, spell.source),
              subtitle: compendiumSubtitle(
                shown: spell.name,
                original: spell.originalName,
                facts: [
                  spellLevelLabel(l, spell.level),
                  if (spell.school case final school?) schoolLabel(school),
                  if (spell.concentration) l.catalogSpellConcentration,
                  if (spell.ritual) l.catalogSpellRitual,
                  for (final e in spell.expandedBy) e.label(l),
                ],
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push(Dnd5eRoutes.spell(spell.index)),
            ),
          ),
        ),
      ],
    );
  }
}
