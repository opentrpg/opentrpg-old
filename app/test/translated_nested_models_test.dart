import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/items/item_modes.dart';

import 'translated_content_class_fixtures.dart';
import 'translated_nested_catalog_fixtures.dart';
import 'translated_nested_items_fixtures.dart';
import 'translated_nested_sheet_fixtures.dart';

List<T> _all<T>(List<Object?> json, T Function(Map<String, dynamic>) parse) => [
  for (final e in json) parse(Map<String, dynamic>.from(e! as Map)),
];

void main() {
  test('sheet resources, counters, actions, grants and archetypes read originalName', () {
    final resources = _all(nidusSheetResourcesJson, CharacterResource.fromJson);
    expect(
      [for (final r in resources) (r.name, r.originalName)],
      [('Resplandor', 'Glow'), ('Chispas', 'Sparks')],
    );
    final heat = _all(nidusSheetCountersJson, CharacterCounter.fromJson).single;
    expect(
      (heat.name, heat.originalName, heat.thresholds.single.label),
      ('Calor', 'Heat', 'Templado'),
    );
    final vent = _all(nidusSheetCounterActionsJson, CounterAction.fromJson).single;
    expect((vent.name, vent.originalName), ('Desahogo', 'Vent'));
    final unarmed = _all(nidusSheetAttacksJson, CombatAttack.fromJson).single;
    expect((unarmed.name, unarmed.originalName), ('Ataque sin armas', null));
    final shape = _all(nidusSheetEntityGrantsJson, EntityGrant.fromJson).single;
    expect(
      (shape.name, shape.originalName, shape.isForm),
      ('Forma de polilla', 'Moth Shape', true),
    );
    final glow = CompanionFeature.fromJson(nidusSheetCompanionFeatureJson).archetypes.single;
    expect((glow.name, glow.originalName), ('Brillo', 'Glow'));
  });

  test('class resources and starting items read originalName; panel rows parse', () {
    final keeper = ClassDetail.fromJson(nidusKeeperJson);
    final sparks = keeper.resources.single;
    expect(
      (sparks.name, sparks.originalName, sparks.rechargeText),
      ('Chispas', 'Sparks', 'Al alba'),
    );
    final options = keeper.startingEquipment!.choices.single.options;
    expect(
      [for (final o in options) (o.items.single.name, o.items.single.originalName)],
      [('Nest Staff', null), ('Bolsa del nido', 'Nest Pouch')],
    );
    expect((keeper.language, keeper.original), ('en', null));
  });

  test('creature actions, item modes and background tables read originalName', () {
    final dust = Beast.fromJson(nidusMothJson).actions.single;
    expect((dust.name, dust.originalName), ('Polvo', 'Dust'));
    final staff = ItemDetail.fromJson(nidusStaffJson);
    final modes = ItemModeSet.maybeFromJson(staff.system)!.modes;
    expect([for (final m in modes) (m.name, m.originalName)], [('Punta', 'Tip'), ('Butt', null)]);
    final omens = Background.fromJson(nidusWatcherJson).optionalTables.single;
    expect((omens.name, omens.originalName), ('Augurios', 'Omens'));
  });

  test('an option detail reads language, original and its resolved set name', () {
    final steady = OptionDetail.fromJson(lumenSteadyJson);
    expect((steady.name, steady.language, steady.setName), ('Mano firme', 'es', 'Feats'));
    expect(
      (steady.original?.name, steady.original?.text('trigger')),
      ('Steady Hand', 'When you aim'),
    );
  });
}
