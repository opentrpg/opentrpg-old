import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/data/npc_name_models.dart';

import 'catalog_builders.dart';
import 'catalog_creation_fake.dart';
import 'catalog_creature_fake.dart';
import 'catalog_fake_base.dart';
import 'catalog_npc_fake.dart';
import 'catalog_reference_fake.dart';
import 'fakes.dart';

export 'catalog_builders.dart';
export 'catalog_creation_fake.dart';
export 'catalog_npc_fake.dart';

class FakeCatalogRepository extends Object
    with
        CatalogFakeBase,
        CatalogReferenceFake,
        CatalogCreatureFake,
        CatalogNpcFake,
        CatalogCreationFake
    implements CatalogRepository {
  FakeCatalogRepository({
    this.spellList = const [],
    this.itemList = const [],
    this.classList = const [],
    this.classDetails = const {},
    this.spellDetails = const {},
    this.itemDetails = const {},
    this.raceList = const [],
    this.raceDetails = const {},
    this.conditionList = const [],
    this.backgroundList = const [],
    this.equipmentCategories = const {},
    this.sourceList = const [CatalogSource(id: 'srd', name: 'SRD 5.1')],
    this.trinketList = const [],
    this.rollTableList = const [],
    this.beastList = const [],
    this.featureDetails = const {},
    this.ruleList = const [],
    this.referenceEntries = const [],
    this.skillList = const [],
    this.npcNameTables = const [defaultNpcNameTable],
    Map<String, Set<String>>? enabledPacks,
  }) : enabledPacks = enabledPacks ?? {};

  final List<SpellSummary> spellList;
  final List<ItemSummary> itemList;
  @override
  final List<ClassSummary> classList;
  @override
  final Map<String, ClassDetail> classDetails;
  final Map<String, SpellDetail> spellDetails;
  final Map<String, ItemDetail> itemDetails;
  @override
  final List<RaceSummary> raceList;
  @override
  final Map<String, RaceDetail> raceDetails;
  @override
  final List<Condition> conditionList;
  @override
  final List<Background> backgroundList;
  @override
  final Map<String, EquipmentCategory> equipmentCategories;
  final List<CatalogSource> sourceList;
  @override
  final List<Trinket> trinketList;
  @override
  final List<RollTable> rollTableList;

  @override
  final Map<String, Feature> featureDetails;

  @override
  final List<Beast> beastList;
  @override
  final List<BeastQuery> beastCalls = [];

  @override
  final List<Rule> ruleList;
  @override
  final List<ReferenceEntry> referenceEntries;
  @override
  final List<Skill> skillList;
  @override
  final List<NpcNameTable> npcNameTables;

  @override
  final Map<String, Set<String>> enabledPacks;

  @override
  final List<({String? type, String? campaignId})> beastScopes = [];

  final List<SpellCall> spellCalls = [];
  final List<String?> spellTagCalls = [];
  final List<({String? search, String? category, int page})> itemCalls = [];
  final List<String?> itemGroupCalls = [];
  final Map<String, String> itemGroupOf = {};

  @override
  Future<List<CatalogSource>> sources({String? campaignId}) async {
    fail();
    campaignCalls.add(campaignId);
    final enabled = campaignId == null ? null : enabledPacks[campaignId];
    return [
      for (final s in sourceList)
        CatalogSource(
          id: s.id,
          name: s.name,
          version: s.version,
          isBase: s.isBase || s.id == 'srd',
          enabled: campaignId == null
              ? s.enabled
              : s.id == 'srd' || s.isBase || (enabled?.contains(s.id) ?? s.enabled ?? false),
        ),
    ];
  }

  @override
  Future<Attribution> attribution() async =>
      const Attribution(ruleset: 'srd-5.1', license: 'CC-BY-4.0', text: fakeAttributionText);

  @override
  Future<Page<SpellSummary>> spells({
    String? search,
    int? level,
    String? classIndex,
    String? school,
    bool? ritual,
    bool? concentration,
    String? tag,
    int page = 1,
    int pageSize = 50,
    String? campaignId,
  }) async {
    fail();
    spellTagCalls.add(tag);
    spellCalls.add((
      search: search,
      level: level,
      classIndex: classIndex,
      page: page,
      pageSize: pageSize,
    ));
    final q = (search ?? '').toLowerCase();
    final filtered = scoped(spellList, (s) => s.source, campaignId)
        .where(
          (s) =>
              (level == null || s.level == level) &&
              (concentration == null || s.concentration == concentration) &&
              (tag == null || s.tags.contains(tag)) &&
              s.name.toLowerCase().contains(q),
        )
        .toList();
    return slice(filtered, page, pageSize);
  }

  @override
  Future<SpellDetail> spellDetail(String index) async {
    fail();
    return spellDetails[index] ?? (throw dioError(404));
  }

  @override
  Future<Page<ItemSummary>> items({
    String? search,
    List<String> alsoIndexes = const [],
    String? category,
    String? rarity,
    String? group,
    int page = 1,
    int pageSize = 50,
    String? campaignId,
  }) async {
    fail();
    itemCalls.add((search: search, category: category, page: page));
    itemGroupCalls.add(group);
    final q = (search ?? '').toLowerCase();
    final filtered = scoped(itemList, (i) => i.source, campaignId)
        .where(
          (i) =>
              (category == null || i.category == category) &&
              (group == null || itemGroupOf[i.id] == group) &&
              (i.name.toLowerCase().contains(q) || alsoIndexes.contains(i.index)),
        )
        .toList();
    return slice(filtered, page, pageSize);
  }

  @override
  Future<ItemDetail> itemDetail(String id) async {
    fail();
    return itemDetails[id] ?? (throw dioError(404));
  }
}
