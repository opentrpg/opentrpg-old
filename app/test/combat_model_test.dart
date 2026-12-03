import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';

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
      expect(combat.onceSinceLongRest.single.used, isTrue);

      final bare = CharacterDetail.fromJson(makeCharacterJson()).combat;
      expect(bare.attacks, isEmpty);
      expect(bare.pactSlots, isNull);
      expect(bare.panels, isEmpty);
    });

    test('an attack with ammunition or a range that is not thrown is ranged', () {
      const bow = CombatAttack(name: 'Longbow', properties: ['Ammunition'], range: '150/600');
      const dagger = CombatAttack(name: 'Dagger', properties: ['Thrown'], range: '20/60');
      const sword = CombatAttack(name: 'Longsword');
      expect(bow.isRanged, isTrue);
      expect(dagger.isRanged, isFalse);
      expect(sword.isRanged, isFalse);
    });
  });
}
