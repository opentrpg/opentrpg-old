import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';

import 'class_panel_renderer_fixtures.dart';

String _text(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data ?? '';

void main() {
  group('values and uses', () {
    testWidgets('values draw as label: value', (tester) async {
      await pumpPanel(tester, barbarianJson(), FakeRunner());
      expect(_text(tester, 'rage-damage-value-bonus'), 'Damage bonus: 3');
      expect(_text(tester, 'brutal-critical-value-dice'), 'Extra dice: 1');
    });

    testWidgets('an action row draws the remaining and maximum uses of its cost', (tester) async {
      await pumpPanel(tester, barbarianJson(), FakeRunner());
      expect(_text(tester, 'rage-uses'), '3 / 4 uses');
      await pumpPanel(tester, bardJson(), FakeRunner());
      expect(_text(tester, 'cutting-words-uses'), '2 / 3 uses');
    });

    testWidgets('an active state draws its modifiers and an idle one does not', (tester) async {
      await pumpPanel(tester, barbarianJson(active: true), FakeRunner());
      expect(_text(tester, 'rage-modifier-0'), '+3 damage');
      await pumpPanel(tester, barbarianJson(), FakeRunner());
      expect(find.byKey(const Key('rage-modifier-0')), findsNothing);
    });

    testWidgets('an attack bonus modifier reads as a bonus to attack', (tester) async {
      final json = barbarianJson(active: true);
      final rage = (json['rows']! as List).first as Map;
      ((rage['effects']! as List).single as Map)['modifiers'] = [
        {'kind': 'attackBonus', 'value': 2, 'conditionText': null},
      ];
      await pumpPanel(tester, json, FakeRunner());
      expect(_text(tester, 'rage-modifier-0'), '+2 to attack');
    });
  });

  group('list items', () {
    testWidgets('the spellbook marks the prepared spells and counts them against the maximum', (
      tester,
    ) async {
      await pumpPanel(tester, wizardJson(), FakeRunner(), preparedMax: 6, preparedCount: 1);
      expect(_text(tester, 'spellbook-prepared-count'), '1 of 6 prepared');
      expect(
        tester.widget<Icon>(find.byKey(const Key('spellbook-prepared-light'))).icon,
        isNot(tester.widget<Icon>(find.byKey(const Key('spellbook-prepared-magic-missile'))).icon),
      );
    });

    testWidgets('without a prepared maximum there is no count', (tester) async {
      await pumpPanel(tester, wizardJson(), FakeRunner());
      expect(find.byKey(const Key('spellbook-prepared-count')), findsNothing);
    });

    testWidgets('an item with a description expands to show it', (tester) async {
      await pumpPanel(tester, warlockJson(), FakeRunner());
      expect(find.textContaining('Charisma modifier'), findsNothing);
      await tester.tap(find.byKey(const Key('eldritch-invocations-item-agonizing-blast')));
      await tester.pumpAndSettle();
      expect(
        _text(tester, 'eldritch-invocations-description-agonizing-blast'),
        'Add your Charisma modifier to the damage of eldritch blast.',
      );
    });

    testWidgets('roll tables are buttons that hand their item to the host', (tester) async {
      final opened = <String>[];
      await pumpPanel(
        tester,
        sorcererJson(),
        FakeRunner(),
        openItem: (context, row, item) => opened.add('${row.source.name}:${item.id}'),
      );
      await tester.tap(find.byKey(const Key('roll-table-open-surge-example')));
      expect(opened, ['rollTables:surge-example']);
    });

    testWidgets('a roll tables row without items draws nothing', (tester) async {
      final json = sorcererJson();
      final row = (json['rows']! as List).cast<Map<String, Object?>>().last;
      row['items'] = <Object?>[];
      await pumpPanel(tester, json, FakeRunner());
      expect(find.byKey(const Key('wild-tables-row')), findsOneWidget);
      expect(find.byType(OutlinedButton), findsNothing);
    });
  });

  group('die rows', () {
    testWidgets('a die with a resource spends one use, then rolls the result dice', (tester) async {
      final runner = FakeRunner()
        ..results = const [PanelEffectResult(kind: 'die', value: 1, dice: 'd8')];
      await pumpPanel(tester, bardJson(), runner);
      expect(find.byKey(const Key('bardic-inspiration-roll')), findsNothing);
      await tester.tap(find.byKey(const Key('bardic-inspiration-use')));
      await tester.pumpAndSettle();
      expect(runner.calls.single.row, isA<DieRow>());
      expect(runner.calls.single.params, isEmpty);
      expect(_text(tester, 'dice-result-total'), '4');
    });

    testWidgets('a die without a resource only rolls', (tester) async {
      final runner = FakeRunner();
      await pumpPanel(tester, bardJson(), runner);
      expect(find.byKey(const Key('song-of-rest-use')), findsNothing);
      await tester.tap(find.byKey(const Key('song-of-rest-roll')));
      await tester.pumpAndSettle();
      expect(runner.calls, isEmpty);
      expect(_text(tester, 'dice-result-total'), '4');
    });

    testWidgets('a spent die resource or a read-only sheet disables the spend', (tester) async {
      final runner = FakeRunner();
      await pumpPanel(tester, bardJson(used: 3), runner);
      await tester.tap(find.byKey(const Key('bardic-inspiration-use')), warnIfMissed: false);
      await pumpPanel(tester, bardJson(), runner, canEdit: false);
      await tester.tap(find.byKey(const Key('bardic-inspiration-use')), warnIfMissed: false);
      expect(runner.calls, isEmpty);
    });
  });

  group('concentration rows', () {
    testWidgets('Hunter\'s Mark shows the server active flag, its info and its critical roll', (
      tester,
    ) async {
      await pumpPanel(tester, rangerJson(marking: true), FakeRunner());
      expect(find.byKey(const Key('hunters-mark-active')), findsOneWidget);
      expect(find.byKey(const Key('spell-info-hunters-mark')), findsOneWidget);
      await tester.tap(find.byKey(const Key('hunters-mark-roll')));
      await tester.pumpAndSettle();
      expect(_text(tester, 'dice-result-total'), '4');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('hunters-mark-critical')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('hunters-mark-roll')));
      await tester.pumpAndSettle();
      expect(_text(tester, 'dice-result-total'), '8');
    });

    testWidgets('a concentration without dice has no critical roll', (tester) async {
      final json = rangerJson(marking: true);
      final rows = (json['rows'] as List).cast<Map<String, Object?>>();
      final mark = rows.firstWhere((r) => r['id'] == 'hunters-mark');
      final effect = (mark['effects'] as List).single as Map<String, Object?>;
      effect.remove('dice');
      await pumpPanel(tester, json, FakeRunner());
      expect(find.byKey(const Key('hunters-mark-roll')), findsNothing);
      expect(find.byKey(const Key('hunters-mark-end')), findsOneWidget);
    });

    testWidgets('an idle concentration row is not active', (tester) async {
      await pumpPanel(tester, rangerJson(), FakeRunner());
      expect(find.byKey(const Key('hunters-mark-active')), findsNothing);
      expect(find.byKey(const Key('hunters-mark-end')), findsNothing);
    });
  });
}
