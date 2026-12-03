import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_dnd5e/characters/dnd5e_characters_repository.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/session/data/party_repository.dart';
import 'package:opentrpg_dnd5e/session/party_models.dart' show PartyAdjustment;

import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';

void main() {
  group('endpoints', () {
    Future<(Dnd5eCharactersRepository, AdapterCombat)> repo() async {
      final adapter = AdapterCombat();
      final repository = Dnd5eCharactersRepository(
        ApiClient(
          baseUrl: 'http://localhost',
          dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
        ),
      );
      return (repository, adapter);
    }

    test('damage uses POST /damage and reads the concentration outcome', () async {
      final (repository, adapter) = await repo();
      adapter.body = {
        'character': makeCharacterJson(hitPointsCurrent: 12),
        'outcome': {
          'characterId': 'ch1',
          'damage': 8,
          'hitPointsCurrent': 12,
          'concentratingOn': 'bless',
          'concentrationCheckDc': 10,
          'concentrationEnded': false,
        },
      };
      final result = await repository.applyDamage('ch1', 8);
      expect(adapter.requests.last.method, 'POST');
      expect(adapter.requests.last.path, '/api/v1/systems/dnd5e/characters/ch1/damage');
      expect(adapter.requests.last.data, {'amount': 8});
      expect(result.character.hitPointsCurrent, 12);
      expect(result.outcome.concentratingOn, 'bless');
      expect(result.outcome.concentrationCheckDc, 10);
      expect(result.outcome.concentrationEnded, isFalse);
      expect(result.outcome.affectsConcentration, isTrue);
    });

    test('origin choices, substitutions and rolls use their routes', () async {
      final (repository, adapter) = await repo();
      adapter.body = makeOriginChoicesJson([makeOriginChoiceJson()]);
      final plan = await repository.originChoices('ch1');
      expect(adapter.requests.last.method, 'GET');
      expect(adapter.requests.last.path, '/api/v1/systems/dnd5e/characters/ch1/origin-choices');
      expect(plan.choices.single.kind, OriginChoiceKind.skill);
      expect(plan.choices.single.required, 1);

      await repository.saveOriginChoices('ch1', [
        const LevelUpChoiceAnswer.picks('race.skills', ['insight']),
        const LevelUpChoiceAnswer.feat('race.feat', 'grappler', ability: 'str'),
      ]);
      expect(adapter.requests.last.method, 'PUT');
      expect(adapter.requests.last.path, '/api/v1/systems/dnd5e/characters/ch1/origin-choices');
      expect(adapter.requests.last.data, {
        'choices': [
          {
            'key': 'race.skills',
            'selected': ['insight'],
          },
          {
            'key': 'race.feat',
            'selected': {'feat': 'grappler', 'ability': 'str'},
          },
        ],
      });

      adapter.body = makeCharacterJson();
      await repository.replaceInvalidChoices('ch1', [
        const LevelUpChoiceAnswer.picks('replace.dueling', ['defense']),
      ]);
      expect(adapter.requests.last.method, 'POST');
      expect(adapter.requests.last.path, '/api/v1/systems/dnd5e/characters/ch1/invalid-choices');

      await repository.saveResourceRolls('ch1', 'r1', [14, 3]);
      expect(adapter.requests.last.path, '/api/v1/systems/dnd5e/characters/ch1/resources/r1/rolls');
      expect(adapter.requests.last.data, {
        'values': [14, 3],
      });

      await repository.classAction('ch1', 'natural-recovery', {
        'slotLevels': [2],
      });
      expect(
        adapter.requests.last.path,
        '/api/v1/systems/dnd5e/characters/ch1/class-actions/natural-recovery',
      );
    });

    test('party/adjust returns the damage outcomes', () async {
      final adapter = AdapterCombat();
      final repository = PartyRepository(
        ApiClient(
          baseUrl: 'http://localhost',
          dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
        ),
      );
      adapter.body = {
        'characters': <Object>[],
        'damage': [
          {
            'characterId': 'ch1',
            'damage': 9,
            'hitPointsCurrent': 0,
            'concentratingOn': 'bless',
            'concentrationCheckDc': null,
            'concentrationEnded': true,
          },
        ],
      };
      final result = await repository.adjust('c1', [
        const PartyAdjustment(characterId: 'ch1', hitPointsDelta: -9),
      ]);
      expect(adapter.requests.last.path, '/api/v1/systems/dnd5e/campaigns/c1/party/adjust');
      expect(result.damage.single.concentrationEnded, isTrue);
      expect(result.damage.single.concentratingOn, 'bless');
    });
  });
}
