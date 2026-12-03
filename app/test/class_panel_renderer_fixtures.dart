import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/class_action_runner.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_context.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_view.dart';

Map<String, Object?> barbarianJson({bool active = false, bool available = true}) => {
  'classIndex': 'barbarian',
  'level': 5,
  'rows': [
    {'id': 'rage-count', 'kind': 'counter', 'feature': 'rage', 'remaining': 2, 'max': 3},
    {
      'id': 'rage',
      'kind': 'action',
      'label': 'Start rage',
      'feature': 'rage',
      'actionKind': 'bonus',
      'icon': 'flame',
      'available': available,
      'active': active,
      'remaining': 2,
      'max': 3,
    },
    {'id': 'danger', 'kind': 'note', 'feature': 'danger-sense', 'text': 'Danger sense'},
  ],
};

Map<String, Object?> paladinJson() => {
  'classIndex': 'paladin',
  'subclassIndex': 'devotion',
  'level': 5,
  'rows': [
    {
      'id': 'loh',
      'kind': 'pool',
      'feature': 'lay-on-hands',
      'actionKind': 'action',
      'remaining': 10,
      'max': 25,
      'spend': 'slider',
      'targets': ['self', 'other'],
    },
  ],
};

Map<String, Object?> bardJson() => {
  'classIndex': 'bard',
  'level': 5,
  'rows': [
    {
      'id': 'inspiration',
      'kind': 'die',
      'feature': 'bardic-inspiration',
      'die': 'd8',
      'rollable': true,
      'crit': false,
    },
    {
      'id': 'song',
      'kind': 'note',
      'feature': 'song-of-rest',
      'text': 'Song of rest',
      'values': {'die': 'd6', 'dc': 14},
    },
    {'id': 'forms', 'kind': 'list', 'feature': 'wild-shape', 'source': 'beasts'},
  ],
};

class RunCall {
  const RunCall(this.classIndex, this.row, this.params);

  final String classIndex;
  final PanelRow row;
  final Map<String, Object?> params;
}

class FakeRunner implements ClassActionRunner {
  final calls = <RunCall>[];

  @override
  Future<void> runClassAction(String classIndex, PanelRow row, Map<String, Object?> params) async {
    calls.add(RunCall(classIndex, row, params));
  }
}

PanelContext makeContext(FakeRunner runner, String classIndex, {bool canEdit = true}) =>
    PanelContext(
      classIndex: classIndex,
      canEdit: canEdit,
      runner: runner,
      featureTitle: (feature) => 'Feature $feature',
      listBuilder: (context, row) => Text('list ${row.id}', key: Key('${row.id}-list')),
    );

Future<void> pumpPanel(
  WidgetTester tester,
  Map<String, Object?> json,
  FakeRunner runner, {
  bool canEdit = true,
}) async {
  final data = parsePanels([json]).single;
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SingleChildScrollView(
          child: PanelView(
            rows: data.rows,
            panel: makeContext(runner, data.classIndex, canEdit: canEdit),
          ),
        ),
      ),
    ),
  );
}
