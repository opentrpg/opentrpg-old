import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_dnd5e/characters/dnd5e_characters_repository.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'combat_fixtures.dart';
import 'combat_server_panels_fixtures.dart';
import 'helpers/character_fakes.dart';

void main() {
  test('runClassAction posts classIndex, row and params to class-actions', () async {
    final adapter = AdapterCombat();
    adapter.body = {
      'character': makeCharacterJson(
        combat: combatWithPanels([
          {'classIndex': 'barbarian', 'level': 5, 'rows': <Object?>[]},
        ]),
      ),
      'results': [
        {'kind': 'roll', 'value': 7, 'dice': '1d100', 'target': 'self', 'success': true},
      ],
    };
    final repository = Dnd5eCharactersRepository(
      ApiClient(
        baseUrl: 'http://localhost',
        dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
      ),
    );
    final run = await repository.runClassAction('ch1', 'paladin', 'loh', {
      'amount': 3,
      'target': 'other',
      'targetCharacterId': 'ch2',
    });
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/api/v1/systems/dnd5e/characters/ch1/class-actions');
    expect(request.data, {
      'classIndex': 'paladin',
      'row': 'loh',
      'params': {'amount': 3, 'target': 'other', 'targetCharacterId': 'ch2'},
    });
    expect(run.character.combat.panels.single.classIndex, 'barbarian');
    expect(run.results.single.kind, 'roll');
    expect(run.results.single.value, 7);
    expect(run.results.single.success, isTrue);
    expect(run.results.single.dice, '1d100');
    expect(run.results.single.target, 'self');
  });
}
