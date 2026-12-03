import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'class_panel_renderer_fixtures.dart' show bardJson, clericJson, druidJson, rangerJson;
import 'class_panels_fixtures.dart';
import 'class_panels_six_fixtures.dart';
import 'combat_server_panels_fixtures.dart';

void main() {
  testWidgets('a roll tells the value and whether it succeeded', (tester) async {
    final repo = panelsRepo(clericClasses, [clericJson()]);
    repo.results = const [PanelEffectResult(kind: 'roll', value: 4, success: true)];
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'divine-intervention-use');
    expect(find.text('Rolled 4: success.'), findsOneWidget);
  });

  testWidgets('healing another says the amount and that it is someone else', (tester) async {
    final repo = panelsRepo(clericClasses, [clericJson()]);
    repo.results = const [PanelEffectResult(kind: 'heal', value: 50, target: 'other')];
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'preserve-life-use');
    expect(find.text('Another creature recovers 50 hit points.'), findsOneWidget);
  });

  testWidgets('lay on hands reports the spent amount for the chosen target', (tester) async {
    final repo = paladinRepo();
    repo.results = const [PanelEffectResult(kind: 'pool', value: 1, target: 'self')];
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'loh-use-self');
    expect(find.text('You recover 1 hit points.'), findsOneWidget);
  });

  testWidgets('spending a die says its dice', (tester) async {
    final repo = panelsRepo(bardClasses, [bardJson()]);
    repo.results = const [PanelEffectResult(kind: 'die', value: 1, dice: 'd8')];
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'bardic-inspiration-use');
    expect(find.text('One use spent: d8.'), findsOneWidget);
    expect(repo.runs.single.row, 'bardic-inspiration');
  });

  testWidgets('a state says it started, and it ended after End', (tester) async {
    final repo = panelsRepo(druidClasses, [druidJson()]);
    repo.results = const [PanelEffectResult(kind: 'state', success: true)];
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'wild-shape-use');
    expect(find.textContaining('started.'), findsOneWidget);
    repo.results = const [PanelEffectResult(kind: 'state', success: false)];
    await tapClassPanels(tester, 'wild-shape-end');
    expect(find.textContaining('ended.'), findsOneWidget);
  });

  testWidgets('concentrating says so', (tester) async {
    final repo = panelsRepo(rangerClasses, [rangerJson()]);
    repo.results = const [PanelEffectResult(kind: 'concentrate', success: true)];
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'hunters-mark-use');
    expect(find.textContaining('Concentrating:'), findsOneWidget);
  });

  testWidgets('End on a concentration row ends it and says so once', (tester) async {
    final repo = panelsRepo(rangerClasses, [rangerJson(marking: true)]);
    repo.results = const [PanelEffectResult(kind: 'concentrate', success: false)];
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'hunters-mark-end');
    expect(repo.runs.single.params, {'end': true});
    expect(find.textContaining('ended.'), findsOneWidget);
  });

  testWidgets('a counter row sends the rolled value and says the new total', (tester) async {
    final repo = panelsRepo(fighterOnlyClasses, [_counterPanel]);
    repo.results = const [
      PanelEffectResult(
        kind: 'counter',
        dice: '2d6',
        value: 9,
        key: 'rabia-ejemplo-reserva',
        total: 9,
      ),
    ];
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'aullido-use');
    expect(repo.runs.single.params['value'], isA<int>());
    expect(find.text('Aullido: +9 (now 9).'), findsOneWidget);
  });

  testWidgets('results without a message stay silent', (tester) async {
    final repo = panelsRepo(clericClasses, [clericJson()]);
    repo.results = const [PanelEffectResult(kind: 'spend', value: 1)];
    await pumpClassPanels(tester, characters: repo);
    await tapClassPanels(tester, 'turn-undead-use');
    expect(find.byType(SnackBar), findsNothing);
  });
}

const _counterPanel = <String, Object?>{
  'classIndex': 'fighter',
  'subclassIndex': 'rabia-ejemplo-bestia',
  'level': 3,
  'rows': [
    {
      'id': 'aullido',
      'kind': 'action',
      'feature': null,
      'actionKind': null,
      'icon': null,
      'label': 'Aullido',
      'text': null,
      'resource': null,
      'uses': null,
      'spend': null,
      'targets': null,
      'die': null,
      'bonus': null,
      'crit': false,
      'cost': null,
      'effects': [
        {
          'kind': 'counter',
          'resource': null,
          'amount': null,
          'expr': '2d6',
          'min': 2,
          'max': 12,
          'target': null,
          'from': null,
          'to': null,
          'table': null,
          'budget': null,
          'maxSlotLevel': null,
          'label': null,
          'crit': false,
          'compareOp': null,
          'compareValue': null,
          'key': 'rabia-ejemplo-reserva',
          'rounds': null,
          'spell': null,
          'dice': null,
          'baseDice': null,
          'dicePerLevel': null,
          'cap': null,
          'bonusVs': null,
          'modifiers': null,
        },
      ],
      'values': null,
      'valueLabels': null,
      'costUses': null,
      'source': null,
      'filter': null,
      'items': null,
      'available': true,
      'active': false,
    },
  ],
};
