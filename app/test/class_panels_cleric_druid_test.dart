import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'package:opentrpg_dnd5e/characters/models.dart';

import 'class_panel_renderer_fixtures.dart' show clericJson, druidJson;
import 'class_panels_fixtures.dart';
import 'combat_server_panels_fixtures.dart';

void main() {
  group('cleric from the server panel', () {
    testWidgets('Channel Divinity shows its uses and Turn Undead spends one', (tester) async {
      final repo = panelsRepo(clericClasses, [clericJson()]);
      await pumpClassPanels(tester, characters: repo);
      expect(find.byKey(const Key('class-panel-cleric')), findsOneWidget);
      expect(find.text('1 / 2 uses'), findsOneWidget);
      expect(find.byKey(const Key('destroy-undead-value-cr')), findsOneWidget);
      expect(textClassPanels(tester, 'destroy-undead-value-cr'), '1');

      await tapClassPanels(tester, 'turn-undead-use');
      expect(repo.runs.single.classIndex, 'cleric');
      expect(repo.runs.single.row, 'turn-undead');
      expect(repo.runs.single.params, isEmpty);
    });

    testWidgets('Divine Intervention rolls 1d100 and sends it as params.value', (tester) async {
      final repo = panelsRepo(clericClasses, [clericJson()]);
      await pumpClassPanels(tester, characters: repo, face: 7);
      await tapClassPanels(tester, 'divine-intervention-use');
      expect(repo.runs.single.row, 'divine-intervention');
      expect(repo.runs.single.params, {'value': 7});
    });

    testWidgets('the results of the effects are shown after the run', (tester) async {
      final repo = panelsRepo(clericClasses, [clericJson()]);
      repo.results = const [PanelEffectResult(kind: 'roll', success: true)];
      await pumpClassPanels(tester, characters: repo);
      await tapClassPanels(tester, 'divine-intervention-use');
      expect(find.text('Success.'), findsOneWidget);
      repo.results = const [PanelEffectResult(kind: 'roll', text: 'Your deity does not answer')];
      await tapClassPanels(tester, 'divine-intervention-use');
      expect(find.text('Your deity does not answer'), findsOneWidget);
      repo.results = const [PanelEffectResult(kind: 'roll', success: false)];
      await tapClassPanels(tester, 'divine-intervention-use');
      expect(find.text('Failure.'), findsOneWidget);
    });

    testWidgets('Preserve Life heals another with a fixed amount and no params', (tester) async {
      final repo = panelsRepo(clericClasses, [clericJson()]);
      await pumpClassPanels(tester, characters: repo);
      await tapClassPanels(tester, 'preserve-life-use');
      expect(repo.runs.single.row, 'preserve-life');
      expect(repo.runs.single.params, isEmpty);
    });
  });

  group('druid from the server panel', () {
    testWidgets('Wild Shape spends a use, the server state shows it and End leaves it', (
      tester,
    ) async {
      final repo = panelsRepo(druidClasses, [druidJson()]);
      await pumpClassPanels(tester, characters: repo);
      expect(find.byKey(const Key('wild-shape-active')), findsNothing);

      await tapClassPanels(tester, 'wild-shape-use');
      expect(repo.runs.single.row, 'wild-shape');
      expect(repo.runs.single.params, isEmpty);
      expect(find.byKey(const Key('wild-shape-active')), findsOneWidget);

      await tapClassPanels(tester, 'wild-shape-end');
      expect(repo.runs.last.params, {'end': true});
    });

    testWidgets('the forms come from the server list with their challenge rating', (tester) async {
      await pumpClassPanels(tester, characters: panelsRepo(druidClasses, [druidJson()]));
      expect(find.byKey(const Key('wild-shape-forms-item-wolf')), findsOneWidget);
      expect(find.text('CR 1/4'), findsOneWidget);
      expect(find.text('Crocodile'), findsOneWidget);
    });

    testWidgets('the forms list draws the limits sent as values', (tester) async {
      await pumpClassPanels(tester, characters: panelsRepo(druidClasses, [druidJson()]));
      expect(textClassPanels(tester, 'wild-shape-forms-value-max-cr'), 'max-cr: 1/2');
      expect(textClassPanels(tester, 'wild-shape-forms-value-swim'), 'swim: 1');
      expect(textClassPanels(tester, 'wild-shape-forms-value-fly'), 'fly: 0');
    });

    testWidgets('without a server panel a druid draws no Dart panel', (tester) async {
      await pumpClassPanels(tester, characters: repoClassPanels('druid', 4));
      expect(find.byKey(const Key('class-panel-druid')), findsNothing);
    });
  });
}
