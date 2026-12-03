import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'combat_fixtures.dart' show AdapterCombat;
import 'helpers/catalog_creation_fake.dart';

void main() {
  group('ability score methods', () {
    test('parse every kind from the DTO', () {
      final buy = AbilityScoreMethod.fromJson({
        'index': 'test-buy',
        'kind': 'pointBuy',
        'name': 'Compra inventada',
        'language': 'es',
        'original': {'language': 'en', 'name': 'Invented buy'},
        'description': ['Spend them.'],
        'source': 'test-pack',
        'budget': 12,
        'min': 6,
        'max': 11,
        'costs': {'6': 0, '7': 1, '8': 2, '9': 3, '10': 4, '11': 5},
      });
      expect(buy.kind, AbilityScoreMethodKind.pointBuy);
      expect(buy.displayName, 'Compra inventada');
      expect((buy.language, buy.originalName), ('es', 'Invented buy'));
      expect(buy.description, ['Spend them.']);
      expect(buy.costs[11], 5);
      expect(buy.totalCost([11, 11, 8, 6, 6, 6]), 12);
      expect(buy.canRaise(10, 11), isTrue);
      expect(buy.canRaise(10, 12), isFalse);
      expect(buy.canRaise(11, 0), isFalse);

      final roll = AbilityScoreMethod.fromJson({
        'index': 'test-roll',
        'kind': 'roll',
        'name': 'Invented roll',
        'count': 4,
        'sides': 4,
        'drop': 1,
      });
      expect(roll.displayName, 'Invented roll');
      expect(roll.diceExpression, '4d4kh3');
      expect((roll.rollMin, roll.rollMax), (3, 12));
      expect(inventedRoll.diceExpression, '3d4');

      final list = AbilityScoreMethod.fromJson({
        'index': 'test-list',
        'kind': 'array',
        'name': 'Invented list',
        'values': [9, 9, 8, 8, 7, 7],
      });
      expect(list.values, [9, 9, 8, 8, 7, 7]);
      expect(AbilityScoreMethod.tryParse({'index': 'x', 'kind': 'other'}), isNull);
    });

    test('are read from the campaign catalog and unknown kinds are skipped', () async {
      final adapter = AdapterCombat()
        ..body = [
          {
            'index': 'test-list',
            'kind': 'array',
            'name': 'Invented list',
            'values': [9, 9],
          },
          {'index': 'test-other', 'kind': 'other', 'name': 'Other'},
        ];
      final repository = CatalogRepository(
        ApiClient(
          baseUrl: 'http://localhost',
          dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
        ),
      );
      final methods = await repository.abilityScoreMethods(campaignId: 'c1');
      expect(adapter.requests.last.path, '/api/v1/systems/dnd5e/catalog/ability-score-methods');
      expect(adapter.requests.last.queryParameters, {'campaignId': 'c1'});
      expect(methods.single.index, 'test-list');
    });

    test('the sheet patch carries the method only when given', () {
      const scores = {'str': 9, 'dex': 9, 'con': 8, 'int': 8, 'wis': 7, 'cha': 7};
      expect(const SheetPatch(baseAbilities: scores, abilityScoreMethod: 'test-list').toJson(), {
        'baseAbilities': scores,
        'abilityScoreMethod': 'test-list',
      });
      expect(const SheetPatch(baseAbilities: scores).toJson(), {'baseAbilities': scores});
    });
  });
}
