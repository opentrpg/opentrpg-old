import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/row_icon.dart';
import 'package:opentrpg_dnd5e/items/item_categories.dart';

import 'helpers/icon_expect.dart';
import 'helpers/item_fakes.dart';
import 'items_fixtures.dart';

void main() {
  test('each item category has its icon and ammunition goes by subcategory', () {
    expect(itemCategoryIcon('Weapon'), AppIcons.itemWeapon);
    expect(itemCategoryIcon('AdventuringGear'), AppIcons.itemGear);
    expect(itemCategoryIcon('MagicItem'), AppIcons.itemMagic);
    expect(itemCategoryIcon('AdventuringGear', subcategory: 'ammunition'), AppIcons.itemAmmunition);
    expect(itemCategoryIcon('Other'), AppIcons.itemOther);
    expect(itemCategoryIcon(null), AppIcons.itemOther);
  });

  testWidgets('an inventory row shows its category icon before the name', (tester) async {
    final inventory = FakeInventoryRepository(
      items: {
        'ch1': [
          makeCharacterItem(id: 'sword'),
          makeCharacterItem(
            id: 'ring',
            effective: makeEffective(name: 'Anillo', category: 'MagicItem', damageDice: null),
          ),
        ],
      },
    );
    await pumpAppItems(tester, location: '/characters/ch1', inventory: inventory);
    await openInventoryItems(tester);

    for (final (id, name, icon) in [
      ('sword', 'Longsword', AppIcons.itemWeapon),
      ('ring', 'Anillo', AppIcons.itemMagic),
    ]) {
      final row = find.byKey(Key('inv-item-$id'));
      expectIconBefore(
        tester,
        find.descendant(of: row, matching: find.byType(RowIcon)),
        find.descendant(of: row, matching: find.text(name)),
        expected: icon,
      );
    }
  });
}
