import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:opentrpg_core/features/items/data/models.dart';

import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  testWidgets('an item installed in a vehicle says where and cannot be equipped or sold', (
    tester,
  ) async {
    final inventory = FakeInventoryRepository(
      items: {
        'ch1': [
          CharacterItem(
            id: 'w1',
            templateId: 't-sword',
            quantity: 1,
            equipped: false,
            system: const {'installedIn': 'Coloso de ejemplo'},
            effective: makeEffective(name: 'Mazo de ejemplo'),
          ),
          makeCharacterItem(id: 'free'),
        ],
      },
    );
    await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
    await openInventoryItems(tester);

    expect(find.text('Installed in Coloso de ejemplo'), findsOneWidget);
    await tapItems(tester, find.byKey(const Key('inv-menu-w1')));
    expect(find.text('Equip'), findsNothing);
    expect(find.text('Sell'), findsNothing);
    expect(find.text('View details'), findsOneWidget);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();

    await tapItems(tester, find.byKey(const Key('inv-menu-free')));
    expect(find.text('Equip'), findsOneWidget);
    expect(find.text('Sell'), findsOneWidget);
  });
}
