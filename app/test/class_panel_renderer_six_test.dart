import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'class_panel_renderer_fixtures.dart';

const _slots = [SpellSlot(level: 1, max: 4, used: 3), SpellSlot(level: 2, max: 3, used: 1)];

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

void main() {
  group('wizard', () {
    testWidgets('arcane recovery picks the slots within the server budget', (tester) async {
      final runner = FakeRunner();
      await pumpPanel(tester, wizardJson(), runner, slots: _slots);
      await _tap(tester, 'arcane-recovery-use');
      expect(find.text('Levels selected: 0 / 2'), findsOneWidget);
      await _tap(tester, 'arcane-level-2-plus');
      await _tap(tester, 'arcane-confirm');
      expect(runner.calls.single.params, {
        'slotLevels': [2],
      });
    });

    testWidgets('a spent recovery is disabled and the spellbook lists the spells', (tester) async {
      await pumpPanel(tester, wizardJson(recovery: false), FakeRunner());
      expect(
        tester.widget<FilledButton>(find.byKey(const Key('arcane-recovery-use'))).onPressed,
        isNull,
      );
      expect(find.text('Magic Missile'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.text('Cantrip'), findsOneWidget);
    });
  });

  group('ranger', () {
    testWidgets('hunters mark asks before replacing the concentration', (tester) async {
      final runner = FakeRunner();
      final asked = <String>[];
      await pumpPanel(
        tester,
        rangerJson(),
        runner,
        confirmConcentration: (context, spell) async {
          asked.add(spell);
          return false;
        },
      );
      await _tap(tester, 'hunters-mark-use');
      expect(asked, ['hunters-mark']);
      expect(runner.calls, isEmpty);
    });

    testWidgets('a confirmed hunters mark runs the row without params', (tester) async {
      final runner = FakeRunner();
      await pumpPanel(tester, rangerJson(), runner, confirmConcentration: (_, _) async => true);
      await _tap(tester, 'hunters-mark-use');
      expect(runner.calls.single.row.id, 'hunters-mark');
      expect(runner.calls.single.params, isEmpty);
    });

    testWidgets('lists show their values and the options the server sent', (tester) async {
      await pumpPanel(tester, rangerJson(), FakeRunner());
      expect(find.text('count: 2'), findsOneWidget);
      expect(find.text('Undead'), findsOneWidget);
    });
  });

  group('die rows', () {
    testWidgets('bardic inspiration shows its uses and the die; song of rest has no uses', (
      tester,
    ) async {
      await pumpPanel(tester, bardJson(), FakeRunner());
      expect(find.text('2 / 3 uses'), findsOneWidget);
      expect(find.byKey(const Key('bardic-inspiration-roll')), findsOneWidget);
      expect(find.byKey(const Key('song-of-rest-roll')), findsOneWidget);
      expect(find.text('Roll 1d8'), findsNWidgets(2));
    });

    testWidgets('several dice roll as written and a critical doubles them', (tester) async {
      await pumpPanel(tester, rogueJson(), FakeRunner());
      expect(find.text('Roll 3d6'), findsOneWidget);
      await _tap(tester, 'sneak-attack-critical');
      expect(find.text('Roll 6d6'), findsOneWidget);
      await _tap(tester, 'sneak-attack-roll');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '24');
    });
  });

  testWidgets('a cost-only action runs without params', (tester) async {
    final runner = FakeRunner();
    await pumpPanel(tester, bardJson(), runner);
    await _tap(tester, 'cutting-words-use');
    expect(runner.calls.single.row.id, 'cutting-words');
    expect(runner.calls.single.params, isEmpty);
  });

  testWidgets('warlock lists and notes draw the values sent by the server', (tester) async {
    await pumpPanel(tester, warlockJson(), FakeRunner());
    expect(find.text('known: 4'), findsOneWidget);
    expect(find.text('Agonizing Blast'), findsOneWidget);
    expect(find.byKey(const Key('mystic-arcanum-value-spell-level')), findsOneWidget);
  });
}
