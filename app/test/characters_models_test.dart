import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/characters/domain/change_details.dart';
import 'package:opentrpg_dnd5e/characters/domain/character_format.dart';
import 'package:opentrpg_dnd5e/characters/domain/payload_format.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'helpers/character_fakes.dart';

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));

  group('models and utilities', () {
    test('CharacterDetail reads the stored fields and the sheet', () {
      final detail = CharacterDetail.fromJson(
        makeCharacterJson(
          overrides: [
            {'field': 'speed', 'value': 40, 'note': 'Botas'},
          ],
          pending: [makeChangeRequestJson(type: 'Activate')],
        ),
      );
      expect(detail.status, CharacterStatus.draft);
      expect(detail.baseAbilities['str'], 15);
      expect(detail.sheet.ability('str').modifier, 3);
      expect(detail.sheet.savingThrows['con']!.proficient, isTrue);
      expect(detail.totalLevel, 3);
      expect(detail.overrideOf('speed')!.note, 'Botas');
      expect(detail.hasPendingActivation, isTrue);
      expect(CharacterStatus.draft.label, 'Draft');
      expect(CharacterStatus.active.label, 'Active');
    });

    test('SheetPatch serializes only the present fields', () {
      expect(const SheetPatch().toJson(), isEmpty);
      expect(const SheetPatch().isEmpty, isTrue);
      final json = const SheetPatch(
        name: 'Elara',
        hpMode: HpMode.manual,
        applyRacialBonuses: false,
        classes: [SheetPatchClass(classIndex: 'wizard', level: 2)],
        clear: {'subraceIndex'},
      ).toJson();
      expect(json, {
        'name': 'Elara',
        'hpMode': 'Manual',
        'applyRacialBonuses': false,
        'classes': [
          {'classIndex': 'wizard', 'level': 2},
        ],
        'subraceIndex': null,
      });
    });

    test('point buy and money', () {
      expect(pointBuyCost(8), 0);
      expect(pointBuyCost(13), 5);
      expect(pointBuyCost(15), 9);
      expect(pointBuyTotal([15, 15, 15, 8, 8, 8]), 27);
      expect(copperToGoldText(1500), '15');
      expect(copperToGoldText(1550), '15.5');
      expect(copperToGoldText(1505), '15.05');
      expect(goldTextToCopper('15,5'), 1550);
      expect(goldTextToCopper('abc'), isNull);
      expect(goldTextToCopper('-1'), isNull);
      expect(formatModifier(3), '+3');
      expect(formatModifier(0), '+0');
      expect(formatModifier(-2), '-2');
    });

    test('describePayload gives readable labels and values', () {
      final lines = describePayload(l, {
        'classes': [
          {'classIndex': 'wizard', 'level': 2, 'subclassIndex': 'evocation'},
        ],
        'applyRacialBonuses': true,
        'overrides': [
          {'field': 'armorClass', 'value': 17, 'note': 'Escudo'},
        ],
        'extra': {'a': 1},
      });
      expect(lines[0], (label: 'Classes', value: 'Wizard 2 (Evocation)'));
      expect(lines[1], (label: 'Apply racial bonuses', value: 'Yes'));
      expect(lines[2].value, 'Armor class: 17 (Escudo)');
      expect(lines[3], (label: 'extra', value: 'a: 1'));
    });

    test('describeChange details each request type with its previous value', () {
      final sheet = describeChange(
        makeChangeRequest(
          payload: {'name': 'B', 'copperPieces': 100},
          before: {'name': 'A', 'copperPieces': 20},
        ),
      );
      expect(sheet, isA<SheetChangeDetail>());
      expect((sheet as SheetChangeDetail).fields, [
        (label: 'Name', before: 'A', after: 'B'),
        (label: 'Money', before: '0.2 gp', after: '1 gp'),
      ]);

      final withoutBefore = describeChange(makeChangeRequest(payload: {'name': 'B'}));
      expect((withoutBefore as SheetChangeDetail).fields.single.before, isNull);

      final item = describeChange(
        makeChangeRequest(
          type: 'CustomItem',
          payload: {
            'quantity': 2,
            'overrides': {
              'name': 'Cinturón de oso',
              'modifiers': [
                {'kind': 'AbilitySet', 'target': 'str', 'value': 19},
              ],
            },
          },
        ),
      );
      expect(item, isA<ItemChangeDetail>());
      expect((item as ItemChangeDetail).name, 'Cinturón de oso');
      expect(item.quantity, 2);
      expect(item.custom, isTrue);
      expect(item.modifiers, ['Strength 19']);

      final catalog = describeChange(
        makeChangeRequest(
          type: 'AddItem',
          payload: {'templateId': 't1', 'quantity': 1},
          before: {
            'template': {
              'name': 'Longsword',
              'category': 'Weapon',
              'costCp': 1500,
              'damage': {
                'dice': '1d8',
                'type': {'name': 'Slashing'},
              },
            },
          },
        ),
      );
      expect((catalog as ItemChangeDetail).name, 'Longsword');
      expect(catalog.custom, isFalse);
      expect(catalog.lines.map((l) => l.label), contains('Damage'));
      expect(catalog.lines.firstWhere((l) => l.label == 'Damage').value, '1d8 cortante');

      final remove = describeChange(
        makeChangeRequest(
          type: 'RemoveItem',
          payload: {'itemId': 'i1', 'quantity': 2, 'itemName': 'Flecha'},
          before: {'quantity': 20},
        ),
      );
      expect((remove as RemoveItemDetail).left, 18);

      final money = describeChange(
        makeChangeRequest(
          type: 'AdjustMoney',
          payload: {'deltaCp': -250, 'reason': 'Posada'},
          before: {'copperPieces': 1000},
        ),
      );
      expect((money as MoneyChangeDetail).afterCp, 750);
      expect(money.reason, 'Posada');
    });

    test('request statuses and types have a label', () {
      expect(ChangeRequestStatus.fromApi('Approved').label, 'Approved');
      expect(ChangeRequestType.fromApi('EditSheet').label, 'Sheet edit');
      expect(ChangeRequestType.fromApi('???'), ChangeRequestType.other);
    });

    test('CharacterPermissions by role and status', () {
      CharacterPermissions of(String status, String owner, CampaignRole? role) =>
          CharacterPermissions(
            character: CharacterDetail.fromJson(
              makeCharacterJson(status: status, ownerUserId: owner),
            ),
            myUserId: 'u1',
            myRole: role,
          );
      final playerDraft = of('Draft', 'u1', CampaignRole.player);
      expect(playerDraft.canSubmit, isTrue);
      expect(playerDraft.canActivate, isFalse);
      expect(playerDraft.canDelete, isTrue);
      final playerActive = of('Active', 'u1', CampaignRole.player);
      expect(playerActive.canEdit, isTrue);
      expect(playerActive.canDelete, isFalse);
      final stranger = of('Draft', 'p2', CampaignRole.player);
      expect(stranger.canEdit, isFalse);
      final dm = of('Draft', 'p2', CampaignRole.dm);
      expect(dm.canActivate, isTrue);
      expect(dm.canEdit, isTrue);
      expect(dm.canSubmit, isFalse);
      expect(of('Draft', 'p2', null).canActivate, isFalse);
    });
  });
}
