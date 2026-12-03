import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/ui/source_chip.dart' show NameWithSource;

import '../../characters/domain/character_format.dart' show sizeLabel;
import '../../dnd5e_routes.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../data/beast_models.dart';
import '../data/catalog_controllers.dart';
import '../data/models.dart';
import 'beast_labels.dart' show creaturesMatching;
import 'beast_page.dart';
import 'compendium_lists.dart';
import 'condition_sheet.dart';
import 'detail_widgets.dart';
import '../../ui/measure_format.dart';
import '../../ui/rule_icon_widgets.dart';

class CompendiumClassesTab extends ConsumerWidget {
  const CompendiumClassesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final (_, campaign) = compendiumScopeOf(context, ref);
    return CompendiumLocalList<ClassSummary>(
      value: ref.watch(classesProvider(campaign)),
      onRetry: () => ref.invalidate(classesProvider(campaign)),
      nameOf: (c) => '${c.displayName} ${c.originalName}',
      sourceOf: (c) => c.source,
      emptyText: l.catalogCompendiumNoClasses,
      itemBuilder: (context, c) => ListTile(
        key: Key('class-${c.index}'),
        title: NameWithSource(c.displayName, c.source),
        subtitle: compendiumSubtitle(
          shown: c.displayName,
          original: c.originalName,
          facts: [
            if (c.hitDie != null) l.catalogCompendiumHitDie(c.hitDie!),
            if (c.isSpellcaster) l.catalogCompendiumSpellcaster,
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Dnd5eRoutes.dndClass(c.index)),
      ),
    );
  }
}

class CompendiumRacesTab extends ConsumerWidget {
  const CompendiumRacesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final (_, campaign) = compendiumScopeOf(context, ref);
    return CompendiumLocalList<RaceSummary>(
      value: ref.watch(racesProvider(campaign)),
      onRetry: () => ref.invalidate(racesProvider(campaign)),
      nameOf: (r) => '${r.displayName} ${r.originalName}',
      sourceOf: (r) => r.source,
      emptyText: l.catalogCompendiumNoRaces,
      itemBuilder: (context, r) => ListTile(
        key: Key('race-${r.index}'),
        title: NameWithSource(r.displayName, r.source),
        subtitle: compendiumSubtitle(
          shown: r.displayName,
          original: r.originalName,
          facts: [
            if (r.speed != null) l.catalogCompendiumSpeed(formatFeet(r.speed!)),
            if (r.size case final size?) sizeLabel(size),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => context.push(Dnd5eRoutes.race(r.index)),
      ),
    );
  }
}

class CompendiumBeastsTab extends ConsumerWidget {
  const CompendiumBeastsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (page, campaign) = compendiumScopeOf(context, ref);
    final search = ref.watch(compendiumSearchProvider(page)).trim();
    final creatures = ref.watch(creaturesProvider(campaign));
    final found = search.isEmpty
        ? const <BeastSummary>[]
        : ref.watch(creatureSearchProvider((campaignId: campaign, search: search))).value ??
              const <BeastSummary>[];
    return CompendiumLocalList<BeastSummary>(
      value: creatures.whenData((all) => creaturesMatching(all, search, found)),
      onRetry: () => ref.invalidate(creaturesProvider(campaign)),
      sourceOf: (b) => b.source,
      emptyText: context.l5e.catalogCompendiumNoBeasts,
      itemBuilder: (context, b) => BeastTile(beast: b),
    );
  }
}

class CompendiumConditionsTab extends ConsumerWidget {
  const CompendiumConditionsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final (_, campaign) = compendiumScopeOf(context, ref);
    return CompendiumLocalList<Condition>(
      value: ref.watch(conditionsProvider(campaign)),
      onRetry: () => ref.invalidate(conditionsProvider(campaign)),
      nameOf: (c) => '${c.displayName} ${c.originalName}',
      sourceOf: (c) => c.source,
      emptyText: context.l5e.catalogCompendiumNoConditions,
      itemBuilder: (context, c) => ListTile(
        key: Key('condition-${c.index}'),
        leading: conditionRowIcon(c.index),
        title: NameWithSource(c.displayName, c.source),
        subtitle: c.displayName == c.originalName
            ? null
            : compendiumSubtitle(shown: c.displayName, original: c.originalName),
        trailing: const Icon(Icons.info_outline),
        onTap: () => showConditionSheet(context, c),
      ),
    );
  }
}
