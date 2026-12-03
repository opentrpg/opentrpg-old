import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_renderer_fixtures.dart' show druidJson, panelJson;
import 'class_panels_fixtures.dart';
import 'combat_server_panels_fixtures.dart';

const _slots = [
  {'level': 1, 'max': 4, 'used': 3},
  {'level': 2, 'max': 3, 'used': 1},
];

void main() {
  group('druid: Natural Recovery from the server panel', () {
    testWidgets('the dialog follows the server budget and posts the chosen levels', (tester) async {
      final repo = panelsRepo(druidClasses, [druidJson()], spellSlots: _slots);
      await pumpClassPanels(tester, characters: repo);
      expect(find.text('Natural Recovery'), findsWidgets);

      await tapClassPanels(tester, 'natural-recovery-use');
      expect(find.text('Levels selected: 0 / 2'), findsOneWidget);
      await tapClassPanels(tester, 'arcane-level-1-plus');
      await tapClassPanels(tester, 'arcane-level-1-plus');
      await tapClassPanels(tester, 'arcane-confirm');

      expect(repo.runs.single.classIndex, 'druid');
      expect(repo.runs.single.row, 'natural-recovery');
      expect(repo.runs.single.params, {
        'slotLevels': [1, 1],
      });
    });

    testWidgets('an unavailable recovery stays disabled', (tester) async {
      final repo = panelsRepo(druidClasses, [druidJson(recovery: false)], spellSlots: _slots);
      await pumpClassPanels(tester, characters: repo);
      expect(enabledClassPanels(tester, 'natural-recovery-use'), isFalse);
    });

    testWidgets('a druid of another circle has no recovery row', (tester) async {
      final panel = panelJson('druid', 4, druidRowsWithoutRecovery());
      final repo = panelsRepo(druidClasses, [panel], spellSlots: _slots);
      await pumpClassPanels(tester, characters: repo);
      expect(find.byKey(const Key('natural-recovery-use')), findsNothing);
      expect(find.byKey(const Key('wild-shape-use')), findsOneWidget);
    });
  });
}

List<Map<String, Object?>> druidRowsWithoutRecovery() => [
  for (final row in (druidJson()['rows'] as List).cast<Map<String, Object?>>())
    if (row['id'] != 'natural-recovery') row,
];
