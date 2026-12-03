import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_dnd5e/characters/dnd5e_characters_repository.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'combat_fixtures.dart';
import 'combat_server_panels_fixtures.dart';
import 'helpers/character_fakes.dart';

void main() {
  test('runClassAction posts classIndex, row and params to class-actions/run', () async {
    final adapter = AdapterCombat()
      ..body = makeCharacterJson(
        combat: combatWithPanels([
          {'classIndex': 'barbarian', 'level': 5, 'rows': <Object?>[]},
        ]),
      );
    final repository = Dnd5eCharactersRepository(
      ApiClient(
        baseUrl: 'http://localhost',
        dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
      ),
    );
    final character = await repository.runClassAction('ch1', 'paladin', 'loh', {
      'amount': 3,
      'target': 'other',
      'targetCharacterId': 'ch2',
    });
    final request = adapter.requests.single;
    expect(request.method, 'POST');
    expect(request.path, '/api/v1/systems/dnd5e/characters/ch1/class-actions/run');
    expect(request.data, {
      'classIndex': 'paladin',
      'row': 'loh',
      'params': {'amount': 3, 'target': 'other', 'targetCharacterId': 'ch2'},
    });
    expect(character.combat.panels.single.classIndex, 'barbarian');
  });
}
