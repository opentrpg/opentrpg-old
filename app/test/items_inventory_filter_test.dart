import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

FakeInventoryRepository _inventory() => FakeInventoryRepository(
  items: {
    'ch1': [
      makeCharacterItem(id: 'sword', equipped: true),
      makeCharacterItem(
        id: 'bow',
        effective: makeEffective(name: 'Arco élfico', damageDice: '1d6'),
      ),
      makeCharacterItem(
        id: 'pot',
        templateId: 't-potion',
        effective: makeEffective(name: 'Poción curativa', category: 'Consumable', damageDice: null),
      ),
      makeCharacterItem(
        id: 'oil',
        templateId: 't-oil',
        effective: makeEffective(name: 'Aceite', category: 'Consumable', damageDice: null),
      ),
    ],
  },
);

Finder _tile(String id) => find.byKey(Key('inv-menu-$id'));

void main() {
  testWidgets('the inventory searches without accents and filters by category', (tester) async {
    await pumpAppItems(tester, location: '/characters/ch1', inventory: _inventory());
    await openInventoryItems(tester);

    expect(find.text('Search 4 items'), findsOneWidget);
    expect(find.text('All 4'), findsOneWidget);
    expect(find.text('Equipped 1'), findsOneWidget);
    expect(find.byKey(const Key('inventory-filter-category-Weapon')), findsOneWidget);
    expect(find.byKey(const Key('inventory-filter-category-Consumable')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('inventory-search')), 'POCION');
    await tester.pumpAndSettle();
    expect(find.text('All 1'), findsOneWidget);
    expect(_tile('pot'), findsOneWidget);
    expect(_tile('oil'), findsNothing);
    expect(_tile('sword'), findsNothing);

    await tester.enterText(find.byKey(const Key('inventory-search')), '');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('inventory-filter-category-Weapon')));
    await tester.pumpAndSettle();
    expect(_tile('sword'), findsOneWidget);
    expect(_tile('bow'), findsOneWidget);
    expect(_tile('pot'), findsNothing);

    await tester.tap(find.byKey(const Key('inventory-filter-equipped')));
    await tester.pumpAndSettle();
    expect(_tile('sword'), findsOneWidget);
    expect(_tile('bow'), findsNothing);

    await tester.enterText(find.byKey(const Key('inventory-search')), 'zzz');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('inventory-no-match')), findsOneWidget);
  });
}
