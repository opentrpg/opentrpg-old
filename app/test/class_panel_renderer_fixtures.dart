import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/class_action_runner.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_context.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_view.dart';

export 'class_panel_renderer_rows.dart';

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
