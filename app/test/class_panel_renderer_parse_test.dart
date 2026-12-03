import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json_reader.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';

import 'class_panel_renderer_fixtures.dart';

void main() {
  test('barbarian shape parses a counter and a resolved state action', () {
    final data = parsePanels([barbarianJson(active: true)]).single;
    final counter = data.rows[0] as CounterRow;
    final action = data.rows[1] as ActionRow;
    expect(data.classIndex, 'barbarian');
    expect(data.subclassIndex, isNull);
    expect(data.level, 5);
    expect(counter.remaining, 2);
    expect(counter.max, 3);
    expect(action.actionKind, PanelActionKind.bonus);
    expect(action.icon, isNotNull);
    expect(action.available, isTrue);
    expect(action.active, isTrue);
    expect(data.rows[2], isA<NoteRow>());
  });

  test('paladin shape parses a pool with remaining and two targets', () {
    final data = parsePanels([paladinJson()]).single;
    final pool = data.rows.single as PoolRow;
    expect(data.subclassIndex, 'devotion');
    expect(pool.remaining, 10);
    expect(pool.spend, isA<SliderSpend>());
    expect(pool.targets, [PanelTarget.self, PanelTarget.other]);
  });

  test('bard shape parses a resolved die, note values and a list', () {
    final rows = parsePanels([bardJson()]).single.rows;
    final die = rows[0] as DieRow;
    final note = rows[1] as NoteRow;
    expect(die.die, 'd8');
    expect(die.rollable, isTrue);
    expect(note.values, {'die': 'd6', 'dc': '14'});
    expect((rows[2] as ListRow).source, PanelListSource.beasts);
  });

  test('a fixed spend parses as an integer', () {
    final json = paladinJson();
    ((json['rows']! as List).single as Map)['spend'] = 5;
    final pool = parsePanels([json]).single.rows.single as PoolRow;
    expect((pool.spend as FixedSpend).amount, 5);
  });

  test('unknown row kind fails with a clear error', () {
    final json = paladinJson();
    ((json['rows']! as List).single as Map)['kind'] = 'bogus';
    expect(
      () => parsePanels([json]),
      throwsA(
        isA<PanelParseException>().having((e) => e.message, 'message', contains('unknown row')),
      ),
    );
  });

  test('unknown icon, target and list source fail', () {
    for (final change in [
      ('icon', 'nope'),
      ('targets', ['moon']),
    ]) {
      final json = paladinJson();
      ((json['rows']! as List).single as Map)[change.$1] = change.$2;
      expect(() => parsePanels([json]), throwsA(isA<PanelParseException>()));
    }
    final json = bardJson();
    ((json['rows']! as List)[2] as Map)['source'] = 'nope';
    expect(() => parsePanels([json]), throwsA(isA<PanelParseException>()));
  });

  test('a row other than an action needs a feature for its title', () {
    final json = bardJson();
    ((json['rows']! as List)[0] as Map).remove('feature');
    expect(() => parsePanels([json]), throwsA(isA<PanelParseException>()));
  });

  test('a missing required field fails instead of defaulting', () {
    final json = bardJson();
    ((json['rows']! as List)[0] as Map).remove('rollable');
    expect(() => parsePanels([json]), throwsA(isA<PanelParseException>()));
  });
}
