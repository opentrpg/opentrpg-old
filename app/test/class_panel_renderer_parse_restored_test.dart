import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_effects.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json_reader.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';

import 'class_panel_renderer_fixtures.dart';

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

  test('a modifier with an unknown kind or without a value fails', () {
    for (final modifier in [
      {'kind': 'speed', 'value': 1},
      {'kind': 'damageBonus', 'value': null},
    ]) {
      final json = barbarianJson();
      final effect = (_rows(json).first['effects']! as List).single as Map;
      effect['modifiers'] = [modifier];
      expect(() => parsePanels([json]), throwsA(isA<PanelParseException>()));
    }
  });

  test('notes and lists keep the label of every value', () {
    final rows = parsePanels([barbarianJson()]).single.rows;
    expect((rows[1] as NoteRow).valueLabels, {'bonus': 'Damage bonus'});
    final list = parsePanels([warlockJson()]).single.rows.first as ListRow;
    expect(list.values, {'known': '4'});
    expect(list.valueLabels, {'known': 'Known'});
  });

  test('a value without a label fails parsing, for a note and for a list', () {
    final note = barbarianJson();
    _rows(note)[1]['valueLabels'] = null;
    expect(
      () => parsePanels([note]),
      throwsA(isA<PanelParseException>().having((e) => e.message, 'message', contains('"bonus"'))),
    );
    final list = warlockJson();
    _rows(list).first['valueLabels'] = {'other': 'Other'};
    expect(() => parsePanels([list]), throwsA(isA<PanelParseException>()));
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
