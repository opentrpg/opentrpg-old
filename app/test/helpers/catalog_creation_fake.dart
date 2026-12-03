import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'catalog_fake_base.dart';

mixin CatalogCreationFake on CatalogFakeBase implements CatalogRepository {
  List<AbilityScoreMethod> abilityScoreMethodList = const [];

  final List<String?> abilityScoreMethodCalls = [];

  @override
  Future<List<AbilityScoreMethod>> abilityScoreMethods({String? campaignId}) async {
    fail();
    abilityScoreMethodCalls.add(campaignId);
    return scoped(abilityScoreMethodList, (m) => m.source, campaignId);
  }
}

const inventedPointBuy = AbilityScoreMethod(
  index: 'test-buy',
  kind: AbilityScoreMethodKind.pointBuy,
  name: 'Invented buy',
  description: ['Spend the invented points.'],
  budget: 12,
  min: 6,
  max: 11,
  costs: {6: 0, 7: 1, 8: 2, 9: 3, 10: 4, 11: 5},
);

const inventedArray = AbilityScoreMethod(
  index: 'test-list',
  kind: AbilityScoreMethodKind.array,
  name: 'Invented list',
  values: [9, 9, 8, 8, 7, 7],
);

const inventedRoll = AbilityScoreMethod(
  index: 'test-roll',
  kind: AbilityScoreMethodKind.roll,
  name: 'Invented roll',
  count: 3,
  sides: 4,
);

const inventedRollDrop = AbilityScoreMethod(
  index: 'test-roll-drop',
  kind: AbilityScoreMethodKind.roll,
  name: 'Invented roll with drop',
  count: 4,
  sides: 4,
  drop: 1,
);
