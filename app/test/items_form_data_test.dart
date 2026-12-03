import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';
import 'package:opentrpg_dnd5e/items/domain/item_form_data.dart';

import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';

void main() {
  group('format and models', () {
    test('ItemFormData: modifiers equal to the template are not sent; removing them sends []', () {
      const ring = ItemModifier(kind: 'AbilityBonus', target: 'dex', value: 2);
      const base = ItemFormData(name: 'Anillo', category: 'MagicItem', modifiers: [ring]);
      expect(base.toOverrides(base: base).modifiers, isNull);
      expect(base.toOverrides(base: base).isEmpty, isTrue);

      const stripped = ItemFormData(name: 'Anillo', category: 'MagicItem');
      expect(stripped.toOverrides(base: base).modifiers, isEmpty);
      expect(stripped.toOverrides(base: base).toJson(), {
        'system': {'modifiers': <Object>[]},
      });

      const extra = ItemFormData(
        name: 'Anillo',
        category: 'MagicItem',
        modifiers: [
          ring,
          ItemModifier(kind: 'SpeedBonus', value: 10),
        ],
      );
      expect(extra.toOverrides(base: base).modifiers, hasLength(2));

      expect(stripped.toOverrides().modifiers, isNull);
      expect(extra.toOverrides().modifiers, hasLength(2));
      expect(stripped.toInput().toJson()['modifiers'], <Object>[]);
      expect(extra.toInput().toJson()['modifiers'], [
        {'kind': 'AbilityBonus', 'target': 'dex', 'value': 2},
        {'kind': 'SpeedBonus', 'value': 10},
      ]);
    });
    test('ItemFormData.toOverrides compares with the template', () {
      const base = ItemFormData(name: 'Longsword', category: 'Weapon', damageDice: '1d8');
      const edited = ItemFormData(
        name: 'Longsword',
        category: 'Weapon',
        damageDice: '1d10',
        modifiers: [ItemModifier(kind: 'AttackBonus', value: 1)],
      );
      final overrides = edited.toOverrides(base: base);
      expect(overrides.toJson(), {
        'system': {
          'damageDice': '1d10',
          'modifiers': [
            {'kind': 'AttackBonus', 'value': 1},
          ],
        },
      });
      expect(base.toOverrides(base: base).isEmpty, isTrue);
    });
    test('ItemFormData.toOverrides without a template sends everything that has a value', () {
      const scratch = ItemFormData(name: 'Daga rara', category: 'Weapon', damageDice: '1d4');
      expect(scratch.toOverrides().toJson(), {
        'name': 'Daga rara',
        'category': 'Weapon',
        'system': {'damageDice': '1d4'},
      });
      expect(scratch.toInput().toJson()['requiresAttunement'], false);
    });
    test('describeItemError prefers the detail of a 400', () {
      expect(
        describeItemError(dioProblem(400, 'No tienes suficiente dinero')),
        'No tienes suficiente dinero',
      );
      expect(describeItemError(dioError(400), byStatus: const {400: 'Sin stock'}), 'Sin stock');
      expect(
        describeItemError(dioError(409), byStatus: const {409: 'La tienda está cerrada'}),
        'La tienda está cerrada',
      );
    });
  });
}
