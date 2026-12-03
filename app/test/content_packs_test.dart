import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/content_packs/domain/campaign_content_pack.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'content_packs_fixtures.dart';

void main() {
  group('models', () {
    test('CampaignContentPack.fromJson and missing requirements', () {
      final packs = [
        for (final json in [
          {
            'id': 'srd',
            'name': 'SRD 5.1',
            'version': '5.1',
            'isBase': true,
            'enabled': false,
            'kind': 'Content',
            'language': 'en',
            'translates': <String>[],
          },
          {
            'id': examplePackId,
            'name': 'Reinos',
            'version': '1',
            'isBase': false,
            'enabled': true,
            'requires': [bestiaryPackId, 'srd'],
            'kind': 'Content',
            'language': 'es',
            'translates': <String>[],
          },
          {
            'id': bestiaryPackId,
            'name': 'Bestiario',
            'version': '1',
            'enabled': false,
            'kind': 'Content',
            'language': 'es',
            'translates': <String>[],
          },
        ])
          CampaignContentPack.fromJson(json),
      ];
      expect(packs.first.enabled, isTrue);
      expect(packs[1].requires, [bestiaryPackId, 'srd']);
      expect(missingPackRequirements(packs, {examplePackId}), {
        examplePackId: [bestiaryPackId],
      });
      expect(missingPackRequirements(packs, {examplePackId, bestiaryPackId}), isEmpty);
    });

    test('ClassDetail reads spellcasting, multiclassing, resources and the source', () {
      final detail = ClassDetail.fromJson({
        'index': 'x-clase',
        'name': 'Clase X',
        'hitDie': 8,
        'source': 'x',
        'description': ['Uno.'],
        'subclassLevel': 3,
        'spellcasting': {
          'progression': 'half',
          'preparation': 'known',
          'ritual': false,
          'focus': null,
        },
        'multiclassing': {
          'prerequisites': {'dex': 13},
          'armor': ['light'],
          'weapons': <String>[],
          'tools': <String>[],
          'skills': 1,
        },
        'resources': [
          {
            'key': 'grit',
            'name': 'Grit',
            'max': 'mod:wis',
            'maxByLevel': {'1': 2, '5': 3},
            'recharge': 'ShortRest',
          },
        ],
        'levels': <Object>[],
      });
      expect(detail.source, 'x');
      expect(detail.subclassLevel, 3);
      expect(detail.spellcasting!.progression, 'half');
      expect(detail.multiclassing!.prerequisites, {'dex': 13});
      expect(detail.resources.single.maxByLevel, {1: 2, 5: 3});
      expect(ClassSummary.fromJson({'index': 'x', 'source': 'x'}).source, 'x');
    });

    test('beasts, conditions and sources carry their pack', () {
      final beast = Beast.fromJson({
        'index': 'g',
        'name': 'G',
        'type': 'construct',
        'subtype': 'ejemplo',
        'source': examplePackId,
        'reactions': [
          {'name': 'R', 'description': 'r'},
        ],
        'legendaryActions': [
          {'name': 'L', 'description': 'l'},
        ],
      });
      expect(beast.isBeast, isFalse);
      expect(beast.reactions.single.name, 'R');
      expect(beast.legendaryActions.single.name, 'L');
      expect(BeastSummary.fromJson({'index': 'w', 'name': 'W'}).isBeast, isTrue);
      expect(
        Condition.fromJson({'index': 'c', 'name': 'C', 'source': examplePackId}).source,
        examplePackId,
      );
      final source = CatalogSource.fromJson({
        'id': examplePackId,
        'name': 'R',
        'isBase': false,
        'enabled': true,
      });
      expect(source.enabled, isTrue);
      expect(CatalogSource.fromJson({'id': 'srd', 'name': 'SRD'}).enabled, isNull);
      final item = ItemDetail.fromJson({
        'id': 'i',
        'name': 'I',
        'system': {
          'tool': true,
          'firearm': {'reload': null, 'misfire': 3},
        },
      });
      expect(item.isTool, isTrue);
      expect(item.firearmReload, isNull);
      expect(item.firearmMisfire, 3);
    });
  });
}
