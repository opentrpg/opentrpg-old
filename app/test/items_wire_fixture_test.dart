import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' hide Page;
import 'package:opentrpg_dnd5e/characters/domain/item_change_detail.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

const _fixture = '../server/tests/OpenTrpg.Core.Api.Tests/Fixtures/api-regression.json';

Map<String, dynamic> _body(String step) {
  final steps = jsonDecode(File(_fixture).readAsStringSync()) as List;
  final entry = steps.firstWhere((e) => (e as Map)['step'] == step) as Map;
  return Map<String, dynamic>.from(entry['body'] as Map);
}

void main() {
  group('item wire from the server fixture', () {
    test('catalog.item: detail reads the rules from system', () {
      final item = ItemDetail.fromJson(_body('catalog.item'));
      expect((item.cost, item.weight), (1500, 3.0));
      expect(item.damage?.dice, '1d8');
      expect(item.damage?.versatileDice, '1d10');
      expect(item.properties, ['versatile']);
      expect(item.armor, isNull);
      expect(item.rangeNormal, isNull);
      expect(item.requiresAttunement, isFalse);
    });

    test('catalog.items: summary reads rarity from system', () {
      final items = _body('catalog.items.potion')['items'] as List;
      final summary = ItemSummary.fromJson(Map<String, dynamic>.from(items.first as Map));
      expect(summary.rarity, 'Varies');
      expect(summary.cost, isNull);
    });

    test('homebrew.get: modifiers and attunement', () {
      final item = ItemDetail.fromJson(_body('homebrew.get'));
      expect(item.rarity, 'Uncommon');
      expect(item.requiresAttunement, isTrue);
      expect(item.modifiers.single.kind, 'AttackBonus');
    });

    test('inventory.add.dm: effective item and attuned flag', () {
      final character = CharacterItem.fromJson(_body('inventory.add.dm'));
      expect(character.effective.weight, 3.0);
      expect(character.effective.damage?.dice, '1d8');
      expect(character.effective.attackBonus, 0);
      expect(character.system['attuned'], isFalse);
    });

    test('inventory.add.player: the change request template', () async {
      final request = _body('inventory.add.player');
      final l = await Dnd5eLocalizations.delegate.load(const Locale('en'));
      final detail = describeItemChange(
        l,
        Map<String, dynamic>.from(request['payload'] as Map),
        Map<String, dynamic>.from(request['before'] as Map),
      );
      expect(detail.name, 'Potion of Healing');
      expect(detail.custom, isFalse);
    });
  });
}
