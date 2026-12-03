import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

import 'catalog_fake_base.dart';
import 'fakes.dart';

mixin CatalogCreatureFake on CatalogFakeBase implements CatalogRepository {
  List<ClassSummary> get classList;
  Map<String, ClassDetail> get classDetails;
  List<RaceSummary> get raceList;
  Map<String, RaceDetail> get raceDetails;
  List<Beast> get beastList;
  List<BeastQuery> get beastCalls;
  List<({String? type, String? campaignId})> get beastScopes;
  final Map<String, List<String>> beastAliases = {};

  @override
  Future<List<ClassSummary>> classes({String? campaignId}) async {
    fail();
    return scoped(classList, (c) => c.source, campaignId);
  }

  @override
  Future<ClassDetail> classDetail(String index) async {
    fail();
    return classDetails[index] ?? (throw dioError(404));
  }

  @override
  Future<List<RaceSummary>> races({String? campaignId}) async {
    fail();
    return scoped(raceList, (r) => r.source, campaignId);
  }

  @override
  Future<RaceDetail> raceDetail(String index) async {
    fail();
    return raceDetails[index] ?? (throw dioError(404));
  }

  @override
  Future<List<BeastSummary>> creatures({
    double? maxCr,
    bool? fly,
    bool? swim,
    String? search,
    String? type,
    bool? companionOnly,
    String? campaignId,
  }) async {
    fail();
    beastCalls.add((maxCr: maxCr, fly: fly, swim: swim));
    beastScopes.add((type: type, campaignId: campaignId));
    return [
      for (final b in scoped(beastList, (b) => b.source, campaignId))
        if ((maxCr == null || b.challengeRating <= maxCr) &&
            (fly == null || b.flies == fly) &&
            (swim == null || b.swims == swim) &&
            (type == null || b.type == type) &&
            (search == null || matchesAnyName([b.name, ...?beastAliases[b.index]], search)))
          b,
    ];
  }

  @override
  Future<Beast> creature(String index) async {
    fail();
    return beastList.firstWhere((b) => b.index == index, orElse: () => throw dioError(404));
  }
}
