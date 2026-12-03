import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_core/features/items/domain/items_format.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' hide Page;
import 'package:opentrpg_dnd5e/catalog/domain/item_modifier_format.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';
import 'package:opentrpg_dnd5e/items/money_format.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

void main() {
  group('format and models', () {
    test('formatMoney writes gold with a narrow space between thousands', () {
      expect(formatMoney(0), '0 gp');
      expect(formatMoney(1550), '15.5 gp');
      expect(formatMoney(1234), '12.34 gp');
      expect(formatMoney(-250), '-2.5 gp');
      expect(formatMoney(123450000), '1\u202F234\u202F500 gp');
      expect(formatMoney(999900), '9999 gp');
      expect(formatMoney(1234550, language: 'es'), '12\u202F345,5 po');
    });
    test('the coin breakdown lists pp, gp, sp and cp', () {
      expect(moneyBreakdown(1234), ['1 pp', '2 gp', '3 sp', '4 cp']);
      expect(moneyBreakdown(0), isEmpty);
      expect(moneyBreakdown(-250, language: 'es'), ['-2 po', '-5 pp']);
    });
    test('parseGoldToCp accepts comma and sign only when allowed', () {
      expect(parseGoldToCp('15,5'), 1550);
      expect(parseGoldToCp('-2'), isNull);
      expect(parseGoldToCp('-2', allowNegative: true), -200);
      expect(parseGoldToCp('abc'), isNull);
    });
    test('canEquip admits items without an equipment category that do something', () {
      const bonus = ItemModifier(kind: 'AbilityBonus', target: 'str', value: 2);
      expect(canEquip(dnd5eEffectiveItem(name: 'Espada', category: 'Weapon')), isTrue);
      expect(
        canEquip(dnd5eEffectiveItem(name: 'Amuleto', category: 'Other', modifiers: [bonus])),
        isTrue,
      );
      expect(
        canEquip(dnd5eEffectiveItem(name: 'Broche', category: 'AdventuringGear', effects: ['Luz'])),
        isTrue,
      );
      expect(canEquip(dnd5eEffectiveItem(name: 'Cuerda', category: 'AdventuringGear')), isFalse);
      expect(
        canEquip(dnd5eEffectiveItem(name: 'Elixir', category: 'Consumable', modifiers: [bonus])),
        isFalse,
      );
    });
    test('sellPayoutCp applies the buyback percentage', () {
      expect(sellPayoutCp(unitCp: 1500, quantity: 1, buybackPercent: 50), 750);
      expect(sellPayoutCp(unitCp: 1500, quantity: 3, buybackPercent: 25), 1125);
    });
    test('ItemOverrides.toJson only sends the defined fields', () {
      expect(const ItemOverrides().toJson(), isEmpty);
      final overrides = dnd5eItemOverrides(damageDice: '1d10', stealthDisadvantage: false);
      expect(overrides.toJson(), {
        'system': {
          'damage': {'dice': '1d10'},
          'armor': {'stealthDisadvantage': false},
        },
      });
      expect(overrides.definedFields, {'damage', 'armor'});
      expect(
        ItemOverrides.fromJson({
          'name': 'X',
          'system': {'effects': <String>[]},
        }).toJson(),
        {
          'name': 'X',
          'system': {'effects': <String>[]},
        },
      );
    });
    test('CharacterItem.fromJson reads overrides and the effective item', () {
      final item = CharacterItem.fromJson({
        'id': 'i1',
        'templateId': 't1',
        'quantity': 2,
        'equipped': true,
        'overrides': {
          'system': {
            'damage': {'dice': '1d10'},
          },
        },
        'effective': {
          'name': 'Longsword',
          'category': 'Weapon',
          'system': {
            'rarity': 'VeryRare',
            'damage': {'dice': '1d10', 'type': 'Slashing', 'versatile': '1d12'},
            'armor': {'base': 16, 'addDex': false, 'stealthDisadvantage': true},
            'range': {'normal': 5},
            'attackBonus': 1,
            'effects': ['+1 a ataque y daño'],
          },
        },
        'isCustom': true,
      });
      expect(item.hasOverrides, isTrue);
      expect(item.isMarked, isTrue);
      expect(item.overrides.damageDice, '1d10');
      expect(item.effective.damage!.versatileDice, '1d12');
      expect(item.effective.armor!.baseAc, 16);
      expect(item.effective.armor!.stealthDisadvantage, isTrue);
      expect(item.effective.rangeNormal, 5);
      expect(item.effective.attackBonus, 1);
    });
    test('modifiers are read from ItemDetail, EffectiveItem and ItemOverrides', () {
      final modifiersJson = [
        {'kind': 'AbilityBonus', 'target': 'dex', 'value': 3},
        {'kind': 'SaveBonus', 'target': null, 'value': 1},
        {'kind': 'ArmorClassBonus', 'value': 1},
      ];
      final expected = [
        const ItemModifier(kind: 'AbilityBonus', target: 'dex', value: 3),
        const ItemModifier(kind: 'SaveBonus', value: 1),
        const ItemModifier(kind: 'ArmorClassBonus', value: 1),
      ];
      expect(
        ItemDetail.fromJson({
          'id': 'i',
          'name': 'Guantes',
          'system': {'modifiers': modifiersJson},
        }).modifiers,
        expected,
      );
      expect(
        EffectiveItem.fromJson({
          'name': 'Guantes',
          'system': {'modifiers': modifiersJson},
        }).modifiers,
        expected,
      );
      expect(EffectiveItem.fromJson({'name': 'Guantes'}).modifiers, isEmpty);
      expect(
        ItemOverrides.fromJson({
          'system': {'modifiers': modifiersJson},
        }).modifiers,
        expected,
      );
    });
    test('ItemOverrides tells absent modifiers (null) from empty ones ([])', () {
      final keep = ItemOverrides.fromJson({'name': 'X'});
      expect(keep.modifiers, isNull);
      expect(keep.toJson().containsKey('modifiers'), isFalse);

      final remove = ItemOverrides.fromJson({
        'system': {'modifiers': <Object>[]},
      });
      expect(remove.modifiers, isEmpty);
      expect(remove.isEmpty, isFalse);
      expect(remove.toJson(), {
        'system': {'modifiers': <Object>[]},
      });
      expect(remove.definedFields, {'modifiers'});

      final some = dnd5eItemOverrides(
        modifiers: const [ItemModifier(kind: 'AbilitySet', target: 'str', value: 19)],
      );
      expect(some.toJson(), {
        'system': {
          'modifiers': [
            {'kind': 'AbilitySet', 'target': 'str', 'value': 19},
          ],
        },
      });
    });
    test('describeItemModifier gives readable lines', () async {
      final l = await Dnd5eLocalizations.delegate.load(const Locale('en'));
      String d(String kind, int value, [String? target]) =>
          describeItemModifier(l, ItemModifier(kind: kind, target: target, value: value));
      expect(d('AbilityBonus', 3, 'dex'), '+3 Dexterity');
      expect(d('AbilitySet', 19, 'str'), 'Strength 19');
      expect(d('ArmorClassBonus', 1), '+1 AC');
      expect(d('SaveBonus', 1), '+1 to all saves');
      expect(d('SaveBonus', 2, 'wis'), '+2 to the Wisdom save');
      expect(d('SkillBonus', 2, 'stealth'), '+2 Stealth');
      expect(d('SkillBonus', 1), '+1 to all skills');
      expect(d('SpeedBonus', 10), '+10 ft. of speed');
      expect(d('HitPointsMaxBonus', -2), '-2 max HP');
      expect(d('ResourceMaxBonus', 1, 'ki'), '+1 to the maximum uses of Ki');
    });
  });
}
