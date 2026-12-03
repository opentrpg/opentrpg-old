import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/systems/data/system_items_provider.dart';
import 'package:opentrpg_core/features/systems/data/systems_repository.dart';
import 'package:opentrpg_core/features/systems/domain/game_system.dart';

import '../helpers/fakes_server.dart';

void main() {
  test('parses the item categories and filters a system declares', () {
    final system = GameSystem.fromJson({
      'id': 'x',
      'name': 'X',
      'items': {
        'categories': [
          {'key': 'Weapon', 'label': 'Weapon'},
          {'key': 'Other', 'label': 'Other'},
        ],
        'filters': [
          {
            'key': 'rarity',
            'label': 'Rarity',
            'values': [
              {'key': 'Rare', 'label': 'Rare'},
              {'key': 'VeryRare', 'label': 'Very rare'},
            ],
          },
          {
            'key': 'magic',
            'label': 'Magic',
            'values': [
              {'key': 'true', 'label': 'Magic items'},
            ],
          },
        ],
      },
    });
    expect(system.items.categories.map((c) => c.key), ['Weapon', 'Other']);
    expect(system.items.choices.single.values.last.label, 'Very rare');
    expect(system.items.toggles.single.key, 'magic');
    expect(GameSystem.fromJson({'id': 'y'}).items.categories, isEmpty);
  });

  test('gives the items of a system by id, or of the default one', () async {
    final container = ProviderContainer(
      overrides: [
        fakeSystemsOverride(const [
          GameSystem(id: 'stress', name: 'Stress', items: SystemItems()),
          dnd5eGameSystem,
        ]),
      ],
    );
    addTearDown(container.dispose);
    final subscription = container.listen(systemItemsProvider(null), (_, _) {});
    addTearDown(subscription.close);
    expect(container.read(systemItemsProvider(null)).categories, isEmpty);
    await container.read(systemsProvider.future);
    expect(container.read(systemItemsProvider(null)).categories.first.key, 'Weapon');
    expect(container.read(systemItemsProvider('stress')).categories, isEmpty);
    expect(container.read(systemItemsProvider('gurps')).filters, isEmpty);
  });
}
