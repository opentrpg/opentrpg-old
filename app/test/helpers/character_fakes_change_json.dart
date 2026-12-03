import 'package:opentrpg_dnd5e/characters/models.dart';

Map<String, dynamic> makeCombatJson({
  List<Map<String, dynamic>>? attacks,
  List<Map<String, dynamic>>? spellSlots,
  Map<String, dynamic>? pactSlots,
  List<Map<String, dynamic>>? resources,
  List<Map<String, dynamic>> quickConsumables = const [],
  List<Map<String, dynamic>> onceSinceLongRest = const [],
}) => {
  'attacks':
      attacks ??
      [
        {
          'itemId': 'it1',
          'name': 'Longsword',
          'attackBonus': 5,
          'damage': '1d8+3',
          'damageType': 'Slashing',
          'versatileDamage': '1d10+3',
          'properties': ['Versatile'],
        },
      ],
  'spellSlots':
      spellSlots ??
      [
        {'level': 1, 'max': 2, 'used': 0},
      ],
  'pactSlots': ?pactSlots,
  'resources':
      resources ??
      [
        {
          'id': 'r1',
          'key': 'second-wind',
          'name': 'Second Wind',
          'max': 1,
          'used': 0,
          'recharge': 'ShortRest',
          'isAuto': true,
        },
      ],
  'quickConsumables': quickConsumables,
  'onceSinceLongRest': onceSinceLongRest,
};

const changeRequestTypeLabels = {
  'Activate': 'Activation',
  'EditSheet': 'Sheet edit',
  'AddItem': 'Add item',
  'RemoveItem': 'Remove item',
  'CustomItem': 'Custom item',
  'AdjustMoney': 'Money adjustment',
  'Other': 'Other',
  'Companion': 'Animal companion',
  'ItemEnhancement': 'Item enhancement',
  'RetrainChoice': 'Enhancement or feat change',
};

Map<String, dynamic> makeChangeRequestJson({
  String id = 'cr1',
  String campaignId = 'c1',
  String characterId = 'ch1',
  String characterName = 'Thorin',
  String requestedByUserId = 'p2',
  String requestedByDisplayName = 'Beto',
  String type = 'EditSheet',
  Map<String, dynamic> payload = const {'name': 'Thorin II'},
  Map<String, dynamic>? before,
  String status = 'Pending',
  String? comment,
}) => {
  'id': id,
  'campaignId': campaignId,
  'characterId': characterId,
  'characterName': characterName,
  'requestedByUserId': requestedByUserId,
  'requestedByDisplayName': requestedByDisplayName,
  'type': type,
  'typeLabel': changeRequestTypeLabels[type] ?? type,
  'payload': payload,
  'before': ?before,
  'status': status,
  'comment': ?comment,
  'createdAt': '2026-10-01T10:00:00Z',
};

ChangeRequest makeChangeRequest({
  String id = 'cr1',
  String requestedByUserId = 'p2',
  String type = 'EditSheet',
  Map<String, dynamic> payload = const {'name': 'Thorin II'},
  Map<String, dynamic>? before,
  String status = 'Pending',
  String? comment,
}) => ChangeRequest.fromJson(
  makeChangeRequestJson(
    id: id,
    requestedByUserId: requestedByUserId,
    type: type,
    payload: payload,
    before: before,
    status: status,
    comment: comment,
  ),
);
