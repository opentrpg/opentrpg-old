import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/systems/unsupported_system_ui.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import '../support/stress_system/stress_system.dart';

CharacterItem _item([Map<String, dynamic> system = const {}]) => CharacterItem(
  id: 'i1',
  effective: const EffectiveItem(name: 'Ring'),
  system: system,
);

Inventory _inventory(Map<String, dynamic> json) =>
    Inventory.fromJson({'items': <Object>[], 'money': 1550, 'totalWeight': 12.5, ...json});

void _expectGeneric(GameSystemUi system) {
  expect(system.isBound(_item({'attuned': true})), isFalse);
  final limits = system.inventoryLimits(
    _inventory({
      'system': {'carryCapacity': 240, 'attunedCount': 2},
    }),
  );
  expect(limits.carryCapacity, isNull);
  expect(limits.boundCount, 0);
  expect(system.formatWeight(3), '3');
  expect(system.formatWeight(12.5), '12.5');
}

void main() {
  group('the unsupported system', () {
    const system = UnsupportedSystemUi('stress');

    test('binds no item, has no capacity and shows a plain weight', () {
      _expectGeneric(system);
      expect(system.builtInSourceLabel, isEmpty);
      final fact = system.itemFacts(const EffectiveItem(name: 'Rope', weight: 3)).single;
      expect(fact.value, '3');
      expect(fact.fields, ['weight']);
    });
  });

  group('the stress system', () {
    const system = StressSystem();

    test('binds no item, has no capacity and shows a plain weight', () {
      _expectGeneric(system);
      expect(system.builtInSourceLabel, 'Base');
    });
  });

  group('D&D 5e', () {
    const system = Dnd5eUi();

    test('an item is bound when its system says attuned', () {
      expect(system.isBound(_item({'attuned': true})), isTrue);
      expect(system.isBound(_item({'attuned': false})), isFalse);
      expect(system.isBound(_item()), isFalse);
      final read = CharacterItem.fromJson({
        'id': 'i2',
        'effective': {'name': 'Ring'},
        'system': {'attuned': true},
      });
      expect(system.isBound(read), isTrue);
    });

    test('the limits come from the inventory system fields', () {
      final inventory = _inventory({
        'system': {'carryCapacity': 240, 'attunedCount': 2},
      });
      expect(inventory.money, 1550);
      expect(inventory.totalWeight, 12.5);
      final limits = system.inventoryLimits(inventory);
      expect(limits.carryCapacity, 240);
      expect(limits.boundCount, 2);

      final bare = system.inventoryLimits(
        Inventory(
          items: [
            _item({'attuned': true}),
            _item(),
          ],
        ),
      );
      expect(bare.carryCapacity, isNull);
      expect(bare.boundCount, 1);
    });

    test('weights are pounds and built-in content is the SRD', () {
      expect(system.formatWeight(3), '3 lb');
      expect(system.formatWeight(12.5), '12.5 lb');
      expect(system.builtInSourceLabel, 'SRD');
    });
  });
}
