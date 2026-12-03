import 'package:flutter/painting.dart' show Color;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/catalog/catalog_sources.dart';

import 'beast_models.dart';
import 'catalog_filters.dart';
import 'catalog_repository.dart';
import 'models.dart';
import 'npc_name_models.dart';

final classesProvider = FutureProvider.autoDispose.family<List<ClassSummary>, String?>((
  ref,
  campaignId,
) {
  watchCatalogScope(ref, campaignId);
  return ref.watch(catalogRepositoryProvider).classes(campaignId: campaignId);
}, retry: catalogNoRetry);

final classColorsProvider = Provider.autoDispose<Map<String, Color>>((ref) {
  final classes = ref.watch(classesProvider(null)).value ?? const <ClassSummary>[];
  return {for (final c in classes) c.index: ?c.color};
});

final racesProvider = FutureProvider.autoDispose.family<List<RaceSummary>, String?>((
  ref,
  campaignId,
) {
  watchCatalogScope(ref, campaignId);
  return ref.watch(catalogRepositoryProvider).races(campaignId: campaignId);
}, retry: catalogNoRetry);

final npcNameTablesProvider = FutureProvider.autoDispose.family<List<NpcNameTable>, String?>((
  ref,
  campaignId,
) async {
  watchCatalogScope(ref, campaignId);
  final tables = await ref.watch(catalogRepositoryProvider).npcNames(campaignId: campaignId);
  return [
    for (final t in tables)
      if (t.isUsable) t,
  ];
}, retry: catalogNoRetry);

final npcNamesAvailableProvider = Provider.autoDispose.family<bool, String?>(
  (ref, campaignId) => ref.watch(npcNameTablesProvider(campaignId)).value?.isNotEmpty ?? false,
);

final backgroundsProvider = FutureProvider.autoDispose.family<List<Background>, String?>((
  ref,
  campaignId,
) {
  watchCatalogScope(ref, campaignId);
  return ref.watch(catalogRepositoryProvider).backgrounds(campaignId: campaignId);
}, retry: catalogNoRetry);

final rulesProvider = FutureProvider.autoDispose.family<List<RuleSummary>, String?>((
  ref,
  campaignId,
) {
  watchCatalogScope(ref, campaignId);
  return ref.watch(catalogRepositoryProvider).rules(campaignId: campaignId);
}, retry: catalogNoRetry);

final abilityScoreMethodsProvider = FutureProvider.autoDispose
    .family<List<AbilityScoreMethod>, String?>((ref, campaignId) {
      watchCatalogScope(ref, campaignId);
      return ref.watch(catalogRepositoryProvider).abilityScoreMethods(campaignId: campaignId);
    }, retry: catalogNoRetry);

final ruleDetailProvider = FutureProvider.autoDispose.family<Rule, String>(
  (ref, index) => ref.watch(catalogRepositoryProvider).rule(index),
  retry: catalogNoRetry,
);

final referenceProvider = FutureProvider.autoDispose.family<Map<String, ReferenceEntry>, String>((
  ref,
  kind,
) async {
  ref.watch(catalogRevisionProvider);
  final entries = await ref.watch(catalogRepositoryProvider).reference(kind);
  return {for (final e in entries) e.index: e};
}, retry: catalogNoRetry);

final skillsProvider = FutureProvider.autoDispose<Map<String, Skill>>((ref) async {
  ref.watch(catalogRevisionProvider);
  final skills = await ref.watch(catalogRepositoryProvider).skills();
  return {for (final s in skills) s.index: s};
}, retry: catalogNoRetry);

final creaturesProvider = FutureProvider.autoDispose.family<List<BeastSummary>, String?>((
  ref,
  campaignId,
) {
  watchCatalogScope(ref, campaignId);
  return ref.watch(catalogRepositoryProvider).creatures(campaignId: campaignId);
}, retry: catalogNoRetry);

final equipmentCategoryProvider = FutureProvider.autoDispose
    .family<EquipmentCategory, ({String index, String? campaignId})>(
      (ref, key) => ref
          .watch(catalogRepositoryProvider)
          .equipmentCategory(key.index, campaignId: key.campaignId),
      retry: catalogNoRetry,
    );

final rollTablesProvider = FutureProvider.autoDispose.family<List<RollTable>, String?>(
  (ref, subclass) => ref.watch(catalogRepositoryProvider).rollTables(subclass: subclass),
  retry: catalogNoRetry,
);

final beastsProvider = FutureProvider.autoDispose.family<List<BeastSummary>, BeastQuery>(
  (ref, q) => ref
      .watch(catalogRepositoryProvider)
      .creatures(maxCr: q.maxCr, fly: q.fly, swim: q.swim, type: 'beast'),
  retry: catalogNoRetry,
);

final beastDetailProvider = FutureProvider.autoDispose.family<Beast, String>(
  (ref, index) => ref.watch(catalogRepositoryProvider).creature(index),
  retry: catalogNoRetry,
);

final conditionsProvider = FutureProvider.autoDispose.family<List<Condition>, String?>((
  ref,
  campaignId,
) {
  watchCatalogScope(ref, campaignId);
  return ref.watch(catalogRepositoryProvider).conditions(campaignId: campaignId);
}, retry: catalogNoRetry);

final attributionProvider = FutureProvider.autoDispose<Attribution>(
  (ref) => ref.watch(catalogRepositoryProvider).attribution(),
  retry: catalogNoRetry,
);

final attributionTextProvider = FutureProvider.autoDispose<String>(
  (ref) async => (await ref.watch(attributionProvider.future)).text,
  retry: catalogNoRetry,
);

final spellDetailProvider = FutureProvider.autoDispose.family<SpellDetail, String>(
  (ref, index) => ref.watch(catalogRepositoryProvider).spellDetail(index),
  retry: catalogNoRetry,
);

final featureDetailProvider = FutureProvider.autoDispose.family<Feature, String>(
  (ref, index) => ref.watch(catalogRepositoryProvider).feature(index),
  retry: catalogNoRetry,
);

final itemDetailProvider = FutureProvider.autoDispose.family<ItemDetail, String>(
  (ref, id) => ref.watch(catalogRepositoryProvider).itemDetail(id),
  retry: catalogNoRetry,
);

final classDetailProvider = FutureProvider.autoDispose.family<ClassDetail, String>(
  (ref, index) => ref.watch(catalogRepositoryProvider).classDetail(index),
  retry: catalogNoRetry,
);

final raceDetailProvider = FutureProvider.autoDispose.family<RaceDetail, String>(
  (ref, index) => ref.watch(catalogRepositoryProvider).raceDetail(index),
  retry: catalogNoRetry,
);

final optionDetailProvider = FutureProvider.autoDispose.family<OptionDetail, String>(
  (ref, index) => ref.watch(catalogRepositoryProvider).option(index),
  retry: catalogNoRetry,
);
