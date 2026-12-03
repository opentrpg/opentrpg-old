import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_effects.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json_reader.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';

import 'class_panel_renderer_fixtures.dart';
import 'helpers/capture_logs.dart';

List<Map<String, Object?>> rowsOf(Map<String, Object?> json) =>
    (json['rows']! as List).cast<Map<String, Object?>>();

void main() {
  test('barbarian rows parse with cost, state effect and values', () {
    final data = parsePanels([barbarianJson(active: true)]).single;
    final rage = data.rows[0] as ActionRow;
    final damage = data.rows[1] as NoteRow;
    expect(data.classIndex, 'barbarian');
    expect(data.subclassIndex, isNull);
    expect(data.level, 9);
    expect(rage.actionKind, PanelActionKind.bonus);
    expect(rage.icon, isNotNull);
    expect(rage.cost!.resource, 'rage');
    expect(rage.effects.single.kind, PanelEffectKind.state);
    expect(rage.effects.single.rounds, 10);
    expect(rage.active, isTrue);
    expect(rage.endable, isTrue);
    expect(rage.needsRolledValue, isFalse);
    expect(damage.values, {'bonus': '3'});
  });

  test('fighter parses a heal effect that needs a rolled value and a counter with uses', () {
    final rows = parsePanels([fighterJson(used: 1)]).single.rows;
    final secondWind = rows[0] as ActionRow;
    final heal = secondWind.effects.single;
    expect((heal.expr, heal.min, heal.max, heal.target), ('1d10+5', 6, 15, PanelTarget.self));
    expect(secondWind.needsRolledValue, isTrue);
    expect(secondWind.available, isFalse);
    expect(secondWind.uses, isNull);
    final surge = rows[1] as CounterRow;
    expect((surge.uses.max, surge.uses.used, surge.uses.remaining), (1, 1, 0));
  });

  test('monk parses a die with its bonus, an action with no effects and an active state', () {
    final rows = parsePanels([monkJson()]).single.rows;
    final die = rows[0] as DieRow;
    expect((die.die, die.bonus, die.crit, die.expression), ('d6', '3', false, '1d6+3'));
    expect((rows[3] as ActionRow).effects, isEmpty);
    expect((rows[4] as ActionRow).active, isTrue);
  });

  test('a die bonus of zero or below shapes the expression', () {
    final json = monkJson();
    rowsOf(json)[0]['bonus'] = '-1';
    expect((parsePanels([json]).single.rows[0] as DieRow).expression, '1d6-1');
    rowsOf(json)[0]['bonus'] = '0';
    expect((parsePanels([json]).single.rows[0] as DieRow).expression, '1d6');
  });

  test('paladin parses a pool with uses, a slider spend and two targets', () {
    final data = parsePanels([paladinJson()]).single;
    final pool = data.rows.single as PoolRow;
    expect(data.subclassIndex, 'devotion');
    expect(pool.remaining, 10);
    expect(pool.spend, isA<SliderSpend>());
    expect(pool.targets, [PanelTarget.self, PanelTarget.other]);
  });

  test('a fixed spend parses from a number or a numeric string', () {
    for (final spend in [5, '5']) {
      final json = paladinJson();
      rowsOf(json).single['spend'] = spend;
      expect(((parsePanels([json]).single.rows.single as PoolRow).spend as FixedSpend).amount, 5);
    }
  });

  test('list rows parse their resolved items', () {
    final rows = parsePanels([listsJson()]).single.rows;
    final forms = rows[0] as ListRow;
    expect(forms.source, PanelListSource.beasts);
    expect(forms.items.map((i) => (i.id, i.name, i.detail)), [
      ('wolf', 'Wolf', '1/4'),
      ('bat', 'Bat', '0'),
    ]);
    expect((rows[2] as ListRow).items.single.id, 'surge');
  });

  test('every icon of the contract maps to an app icon', () {
    for (final icon in [
      'rage', 'heal', 'shield', 'sword', 'fist', 'wind', 'star', 'book', //
      'flame', 'moon', 'eye', 'music', 'paw', 'bolt', 'dice', 'clock',
    ]) {
      final json = monkJson();
      rowsOf(json)[0]['icon'] = icon;
      expect(parsePanels([json]).single.rows[0].icon, isNotNull, reason: icon);
    }
  });

  test('a row with an unknown kind, icon, target, source or effect kind is skipped and logged', () {
    void expectSkipped(Map<String, Object?> json, String id, String what) {
      final logs = captureLogs(() {
        final rows = parsePanels([json]).single.rows;
        expect(rows.map((r) => r.id), isNot(contains(id)));
        expect(rows.length, rowsOf(json).length - 1);
      });
      expect(logs.single, contains(what));
    }

    final kind = paladinJson();
    rowsOf(kind).single['kind'] = 'bogus';
    expectSkipped(kind, 'lay-on-hands', 'unknown row kind');
    final icon = paladinJson();
    rowsOf(icon).single['icon'] = 'nope';
    expectSkipped(icon, 'lay-on-hands', 'icon');
    final target = paladinJson();
    rowsOf(target).single['targets'] = ['moon'];
    expectSkipped(target, 'lay-on-hands', 'targets');
    final source = listsJson();
    rowsOf(source)[0]['source'] = 'nope';
    expectSkipped(source, rowsOf(source)[0]['id']! as String, 'source');
    final effect = barbarianJson();
    (rowsOf(effect)[0]['effects']! as List)[0] = effectJson('teleport', {});
    expectSkipped(effect, 'rage', 'kind');
  });

  test(
    'a counter without uses or a die without its die is skipped, the rest of the panel reads',
    () {
      final counter = monkJson();
      rowsOf(counter)[1]['uses'] = null;
      final logs = captureLogs(() {
        final rows = parsePanels([counter]).single.rows;
        expect(rows.whereType<CounterRow>(), isEmpty);
        expect(rows.map((r) => r.id), contains('martial-arts'));
      });
      expect(logs.single, contains('rows[1].uses'));
      final die = monkJson();
      rowsOf(die)[0]['die'] = null;
      final rows = parsePanels([die]).single.rows;
      expect(rows.whereType<DieRow>(), isEmpty);
      expect(rows.length, rowsOf(die).length - 1);
    },
  );

  test('a row other than an action or a note without a feature is skipped', () {
    final json = monkJson();
    rowsOf(json)[1]['feature'] = null;
    expect(parsePanels([json]).single.rows.map((r) => r.id), isNot(contains('ki')));
  });

  test('a panel without its rows still fails as a whole', () {
    expect(
      () => parsePanels([
        {'classIndex': 'monk', 'level': 5},
      ]),
      throwsA(isA<PanelParseException>()),
    );
  });
}
