import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/domain/change_details.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';
import 'item_enhancements_fixtures.dart';

void main() {
  test('the models read enhancements, feature and grafts', () {
    final c = CharacterDetail.fromJson(enhancementJson());
    expect(c.itemEnhancementFeature!.maxPerItem, 1);
    expect(c.itemEnhancementFeature!.options[1].requiresOptions, ['forja-ejemplo-afilado']);
    expect(c.itemEnhancements.single.breakdowns['attack']!.total, 1);
    expect(c.grafts.map((g) => (g.slot, g.equipped)), [('brazos', true), ('brazos', false)]);
  });

  test('the enhancement request describes the item and its enhancements', () {
    final request = makeChangeRequest(
      type: 'ItemEnhancement',
      payload: {
        'itemId': 'it1',
        'itemName': 'Hacha de ejemplo',
        'options': ['forja-ejemplo-afilado'],
      },
      before: {'itemId': 'it1', 'itemName': 'Hacha de ejemplo', 'options': <String>[]},
    );

    expect(request.type, ChangeRequestType.itemEnhancement);
    expect(request.type.label, 'Item enhancement');
    final detail = describeChange(request) as SheetChangeDetail;
    expect(detail.fields.single.label, 'Mejoras de Hacha de ejemplo');
    expect(detail.fields.single.before, '—');
    expect(detail.fields.single.after, 'Forja ejemplo afilado');
  });
}
