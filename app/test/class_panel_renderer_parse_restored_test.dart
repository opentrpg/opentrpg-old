import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_effects.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';

import 'class_panel_renderer_fixtures.dart';
import 'helpers/capture_logs.dart';

List<Map<String, Object?>> _rows(Map<String, Object?> json) =>
    (json['rows']! as List).cast<Map<String, Object?>>();

void main() {
  test('an action row parses costUses and its state modifiers', () {
    final rage = parsePanels([barbarianJson()]).single.rows.first as ActionRow;
    expect((rage.costUses!.max, rage.costUses!.remaining), (4, 3));
    final modifier = rage.effects.single.modifiers.single;
    expect(modifier.kind, PanelModifierKind.damageBonus);
    expect((modifier.value, modifier.condition), (3, 'in melee and using Strength'));
    expect((parsePanels([fighterJson()]).single.rows.first as ActionRow).costUses, isNull);
  });

  test('an action whose modifier has an unknown kind or no value is skipped', () {
    for (final modifier in [
      {'kind': 'speed', 'value': 1},
      {'kind': 'damageBonus', 'value': null},
    ]) {
      final json = barbarianJson();
      final effect = (_rows(json).first['effects']! as List).single as Map;
      effect['modifiers'] = [modifier];
      final ids = parsePanels([json]).single.rows.map((r) => r.id);
      expect(ids, isNot(contains('rage')));
      expect(ids, contains('rage-damage'));
    }
  });

  test('notes and lists keep the label of every value', () {
    final rows = parsePanels([barbarianJson()]).single.rows;
    expect((rows[1] as NoteRow).valueLabels, {'bonus': 'Damage bonus'});
    final list = parsePanels([warlockJson()]).single.rows.first as ListRow;
    expect(list.values, {'known': '4'});
    expect(list.valueLabels, {'known': 'Known'});
  });

  test('a note or a list with a value without a label is skipped and logged', () {
    final note = barbarianJson();
    _rows(note)[1]['valueLabels'] = null;
    final logs = captureLogs(
      () =>
          expect(parsePanels([note]).single.rows.map((r) => r.id), isNot(contains('rage-damage'))),
    );
    expect(logs.single, contains('"bonus"'));
    final list = warlockJson();
    _rows(list).first['valueLabels'] = {'other': 'Other'};
    expect(parsePanels([list]).single.rows.whereType<ListRow>(), isEmpty);
  });

  test('list items parse prepared and the description paragraphs', () {
    final book = parsePanels([wizardJson()]).single.rows[1] as ListRow;
    expect(book.items.map((i) => i.prepared), [true, false]);
    expect(book.preparedCount, 1);
    final json = warlockJson();
    (_rows(json).first['items']! as List).cast<Map<String, Object?>>().first['description'] = [
      'First.',
      'Second.',
    ];
    final item = (parsePanels([json]).single.rows.first as ListRow).items.single;
    expect(item.description, 'First.\n\nSecond.');
    expect(item.prepared, isFalse);
  });

  test('a die with a resource keeps its resource and uses; one without has neither', () {
    final rows = parsePanels([bardJson()]).single.rows;
    final inspiration = rows[0] as DieRow;
    expect((inspiration.resource, inspiration.uses!.remaining), ('bardic-inspiration', 2));
    final song = rows[1] as DieRow;
    expect((song.resource, song.uses), (null, null));
  });

  test('a run result carries dice and target and ignores any text', () {
    final result = PanelEffectResult.fromJson({
      'kind': 'heal',
      'value': 5,
      'dice': null,
      'target': 'other',
      'text': 'old',
    });
    expect((result.kind, result.value, result.target, result.dice), ('heal', 5, 'other', null));
    final die = PanelEffectResult.fromJson({'kind': 'die', 'value': 1, 'dice': 'd8'});
    expect(die.dice, 'd8');
  });
}
