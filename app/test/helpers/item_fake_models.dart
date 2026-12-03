import 'package:dio/dio.dart';
import 'package:opentrpg_core/core/requirements/requirement.dart';
import 'package:opentrpg_core/features/items/data/models.dart';
import 'package:opentrpg_dnd5e/items/dnd5e_item.dart';

DioException dioProblem(int status, String detail) {
  final options = RequestOptions(path: '/test');
  return DioException(
    requestOptions: options,
    type: DioExceptionType.badResponse,
    response: Response<dynamic>(
      requestOptions: options,
      statusCode: status,
      data: {'title': 'Error', 'status': status, 'detail': detail},
    ),
  );
}

EffectiveItem makeEffective({
  String name = 'Longsword',
  String category = 'Weapon',
  String? damageDice = '1d8',
  bool requiresAttunement = false,
  List<ItemModifier> modifiers = const [],
}) => dnd5eEffectiveItem(
  name: name,
  category: category,
  requiresAttunement: requiresAttunement,
  modifiers: modifiers,
  damage: damageDice == null ? null : ItemDamage(dice: damageDice, type: 'Slashing'),
);

CharacterItem makeCharacterItem({
  String id = 'it1',
  String? templateId = 't-sword',
  String? templateIndex,
  int quantity = 1,
  bool equipped = false,
  bool attuned = false,
  int? charges,
  ItemOverrides overrides = const ItemOverrides(),
  EffectiveItem? effective,
  ElementUses? uses,
}) => CharacterItem(
  id: id,
  templateId: templateId,
  templateIndex: templateIndex,
  quantity: quantity,
  equipped: equipped,
  system: {if (attuned) 'attuned': true},
  charges: charges,
  chargesMax: charges,
  overrides: overrides,
  effective: effective ?? makeEffective(),
  isCustom: templateId == null || !overrides.isEmpty,
  uses: uses,
);
