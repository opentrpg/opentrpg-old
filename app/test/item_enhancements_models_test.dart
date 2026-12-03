import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/domain/change_details.dart';
import 'package:opentrpg_dnd5e/characters/domain/dnd5e_change_request_types.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';

import 'helpers/character_fakes.dart';
import 'item_enhancements_fixtures.dart';

final _en = lookupDnd5eLocalizations(const Locale('en'));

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

    expect(request.type, Dnd5eChangeRequestType.itemEnhancement);
    expect(dnd5eChangeRequestTypeLabel(_en, request.type.apiValue), 'Item enhancement');
    final detail = describeChange(request) as SheetChangeDetail;
    expect(detail.fields.single.label, 'Hacha de ejemplo upgrades');
    expect(detail.fields.single.before, '—');
    expect(detail.fields.single.after, 'Forja ejemplo afilado');
  });
}
