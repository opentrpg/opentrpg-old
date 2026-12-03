import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_context.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_json.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_view.dart';

import 'class_panel_renderer_fixtures.dart';
import 'dice_test.dart' show SequenceRandom;

export 'class_panel_renderer_fixtures.dart';

Map<String, Object?> blocksPanel(List<Map<String, Object?>> rows) => {
  'classIndex': 'penitent',
  'level': 5,
  'rows': rows,
};

Map<String, Object?> blocksUses(int max, int used) => {'max': max, 'used': used};

Future<List<String>> pumpBlocks(
  WidgetTester tester,
  List<Map<String, Object?>> rows,
  FakeRunner runner, {
  String? target,
}) async {
  final restored = <String>[];
  final data = parsePanels([blocksPanel(rows)]).single;
  await tester.pumpWidget(
    ProviderScope(
      overrides: [diceRandomProvider.overrideWithValue(SequenceRandom.always(4))],
      child: MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: PanelView(
              rows: data.rows,
              panel: PanelContext(
                classIndex: 'penitent',
                canEdit: true,
                runner: runner,
                featureTitle: (feature) => 'Feature $feature',
                hitPoints: 31,
                restoreFor: (resource) =>
                    (_) async => restored.add(resource),
                recharge: (_) => 'Short rest',
                pickTarget: (_, _) async => target,
                castSpells: const [(name: 'Shield of Faith', level: 2)],
              ),
            ),
          ),
        ),
      ),
    ),
  );
  return restored;
}
