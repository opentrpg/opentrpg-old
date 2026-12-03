import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'catalog_fake_base.dart';
import 'fakes.dart';

mixin CatalogReferenceFake on CatalogFakeBase implements CatalogRepository {
  List<Condition> get conditionList;
  List<Rule> get ruleList;
  List<ReferenceEntry> get referenceEntries;
  List<Skill> get skillList;
  List<Background> get backgroundList;
  Map<String, EquipmentCategory> get equipmentCategories;
  List<Trinket> get trinketList;
  List<RollTable> get rollTableList;
  Map<String, Feature> get featureDetails;
  final Map<String, OptionDetail> optionDetails = {};

  @override
  Future<List<Condition>> conditions({String? campaignId}) async {
    fail();
    return scoped(conditionList, (c) => c.source, campaignId);
  }

  @override
  Future<List<RuleSummary>> rules({String? search, String? category, String? campaignId}) async {
    fail();
    final q = (search ?? '').toLowerCase();
    return [
      for (final r in scoped(ruleList, (r) => r.source, campaignId))
        if ((category == null || r.category == category) && r.title.toLowerCase().contains(q))
          RuleSummary(
            index: r.index,
            title: r.title,
            category: r.category,
            tags: r.tags,
            source: r.source,
          ),
    ];
  }

  @override
  Future<Rule> rule(String index) async {
    fail();
    return ruleList.firstWhere((r) => r.index == index, orElse: () => throw dioError(404));
  }

  @override
  Future<List<ReferenceEntry>> reference(String kind, {String? campaignId}) async {
    fail();
    return [
      for (final e in scoped(referenceEntries, (e) => e.source, campaignId))
        if (e.kind == kind) e,
    ];
  }

  @override
  Future<List<Skill>> skills() async {
    fail();
    return skillList;
  }

  @override
  Future<List<Background>> backgrounds({String? campaignId}) async {
    fail();
    return scoped(backgroundList, (b) => b.source, campaignId);
  }

  @override
  Future<EquipmentCategory> equipmentCategory(String index, {String? campaignId}) async {
    fail();
    return equipmentCategories[index] ?? (throw dioError(404));
  }

  @override
  Future<List<Trinket>> trinkets({String? campaignId}) async {
    fail();
    return trinketList;
  }

  @override
  Future<List<RollTable>> rollTables({String? subclass, String? campaignId}) async {
    fail();
    return [
      for (final t in rollTableList)
        if (subclass == null || t.subclassIndex == subclass) t,
    ];
  }

  @override
  Future<Feature> feature(String index) async {
    fail();
    final feature = featureDetails[index];
    if (feature == null) throw StateError('Rasgo no encontrado: $index');
    return feature;
  }

  @override
  Future<OptionDetail> option(String index) async {
    fail();
    return optionDetails[index] ?? (throw dioError(404));
  }
}
