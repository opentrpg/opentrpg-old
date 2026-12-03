import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/class_action_runner.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_context.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_view.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel_host/panel_uses.dart';

import 'dice_test.dart' show SequenceRandom;

export 'class_panel_renderer_rows.dart';
export 'class_panel_renderer_slot_rows.dart';
export 'class_panel_six_rows.dart';

class RunCall {
  const RunCall(this.classIndex, this.row, this.params);

  final String classIndex;
  final PanelRow row;
  final Map<String, Object?> params;
}

class FakeRunner implements ClassActionRunner {
  final calls = <RunCall>[];

  @override
  Future<bool> runClassAction(String classIndex, PanelRow row, Map<String, Object?> params) async {
    calls.add(RunCall(classIndex, row, params));
    return true;
  }
}

const slotsFixture = [
  SpellSlot(level: 1, max: 4, used: 2),
  SpellSlot(level: 2, max: 3, used: 2),
  SpellSlot(level: 3, max: 3, used: 3),
];

PanelContext makeContext(
  FakeRunner runner,
  String classIndex, {
  bool canEdit = true,
  List<SpellSlot> slots = slotsFixture,
  Map<String, PanelUses> uses = const {},
  Future<bool> Function(BuildContext, String)? confirmConcentration,
}) => PanelContext(
  classIndex: classIndex,
  canEdit: canEdit,
  runner: runner,
  slots: slots,
  uses: uses,
  confirmConcentration: confirmConcentration,
  featureTitle: (feature) => 'Feature $feature',
  listBuilder: (context, row) => Text('list ${row.id}', key: Key('${row.id}-list')),
);

Future<void> pumpPanel(
  WidgetTester tester,
  Map<String, Object?> json,
  FakeRunner runner, {
  bool canEdit = true,
  List<SpellSlot> slots = slotsFixture,
  Future<bool> Function(BuildContext, String)? confirmConcentration,
}) async {
  final data = parsePanels([json]).single;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [diceRandomProvider.overrideWithValue(SequenceRandom.always(4))],
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PanelView(
              rows: data.rows,
              panel: makeContext(
                runner,
                data.classIndex,
                canEdit: canEdit,
                slots: slots,
                uses: panelUsesByResource(data.rows),
                confirmConcentration: confirmConcentration,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
