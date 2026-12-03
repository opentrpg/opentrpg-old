import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_dnd5e/characters/dnd5e_characters_repository.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';

void main() {
  group('model and repository', () {
    test('CombatSummary is read from the DTO and tolerates its absence', () {
      final detail = CharacterDetail.fromJson(
        makeCharacterJson(
          combat: makeCombatJson(
            pactSlots: {'level': 2, 'max': 2, 'used': 1},
            quickConsumables: [
              {'itemId': 'p1', 'name': 'Potion of Healing', 'quantity': 2, 'charges': null},
            ],
            classPanels: [
              {
                'classIndex': 'barbarian',
                'level': 3,
                'data': {'rageDamageBonus': 2},
              },
            ],
            onceSinceLongRest: [
              {'key': 'second-wind', 'name': 'Second Wind', 'used': true},
            ],
          ),
        ),
      );
      final combat = detail.combat;
      final attack = combat.attacks.single;
      expect(attack.name, 'Longsword');
      expect(attack.attackBonus, 5);
      expect(attack.damage, '1d8+3');
      expect(attack.versatileDamage, '1d10+3');
      expect(attack.isRanged, isFalse);
      expect(combat.spellSlots.single.max, 2);
      expect(combat.pactSlots?.level, 2);
      expect(combat.resources.single.name, 'Second Wind');
      expect(combat.quickConsumables.single.quantity, 2);
      expect(combat.panelOf('barbarian')?.data['rageDamageBonus'], 2);
      expect(combat.panelOf('wizard'), isNull);
      expect(combat.onceSinceLongRest.single.used, isTrue);

      final bare = CharacterDetail.fromJson(makeCharacterJson()).combat;
      expect(bare.attacks, isEmpty);
      expect(bare.pactSlots, isNull);
      expect(bare.classPanels, isEmpty);
    });

    test('an attack with ammunition or a range that is not thrown is ranged', () {
      const bow = CombatAttack(name: 'Longbow', properties: ['Ammunition'], range: '150/600');
      const dagger = CombatAttack(name: 'Dagger', properties: ['Thrown'], range: '20/60');
      const sword = CombatAttack(name: 'Longsword');
      expect(bow.isRanged, isTrue);
      expect(dagger.isRanged, isFalse);
      expect(sword.isRanged, isFalse);
    });

    test('classAction and divineSmite use the contract endpoints', () async {
      final adapter = AdapterCombat();
      final repository = Dnd5eCharactersRepository(
        ApiClient(
          baseUrl: 'http://localhost',
          dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
        ),
      );
      adapter.body = makeCharacterJson();
      await repository.classAction('ch1', 'lay-on-hands', {'amount': 5, 'targetSelf': false});
      expect(adapter.requests.last.method, 'POST');
      expect(
        adapter.requests.last.path,
        '/api/v1/systems/dnd5e/characters/ch1/class-actions/lay-on-hands',
      );
      expect(adapter.requests.last.data, {'amount': 5, 'targetSelf': false});
      await repository.classAction('ch1', 'rage');
      expect(adapter.requests.last.path, '/api/v1/systems/dnd5e/characters/ch1/class-actions/rage');
      expect(adapter.requests.last.data, <String, dynamic>{});

      adapter.body = {'character': makeCharacterJson(name: 'Tras el castigo'), 'damageDice': '3d8'};
      final smite = await repository.divineSmite('ch1', 2);
      expect(
        adapter.requests.last.path,
        '/api/v1/systems/dnd5e/characters/ch1/class-actions/divine-smite',
      );
      expect(adapter.requests.last.data, {'slotLevel': 2});
      expect(smite.damageDice, '3d8');
      expect(smite.character.name, 'Tras el castigo');
    });
  });
}
