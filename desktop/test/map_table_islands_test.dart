import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/fog_brush.dart';
import 'package:opentrpg_core/features/maps/ui/workbench/table_shortcuts.dart';

import 'map_table_helpers.dart';

void main() {
  group('map with islands', () {
    testWidgets('the DM at 1400 dp sees the map full screen with its islands', (tester) async {
      await pumpTable(tester, output: FakeProjectorOutput());
      expect(find.byKey(const Key('map-workbench')), findsOneWidget);
      expect(find.byKey(const Key('island-maps')), findsOneWidget);
      expect(find.byKey(const Key('island-tools')), findsOneWidget);
      expect(find.byKey(const Key('island-table')), findsOneWidget);
      for (final tool in ['move', 'pin', 'reveal', 'cover', 'undo']) {
        expect(find.byKey(Key('tool-$tool')), findsOneWidget);
      }
      await tester.tap(find.byKey(const Key('workbench-map-m2')));
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('workbench-map-name'))).data,
        'Puerto Sombrío',
      );
    });

    testWidgets('without a table on the device there is no "Bring to the table"', (tester) async {
      await pumpTable(tester);
      expect(find.byKey(const Key('table-bring')), findsNothing);
      expect(find.byKey(const Key('map-view-as-players')), findsOneWidget);
    });
  });

  group('atajos', () {
    testWidgets('a letter changes the tool', (tester) async {
      await pumpTable(tester);
      expect(currentTool(tester), MapTool.move);
      await pressKey(tester, LogicalKeyboardKey.keyR);
      expect(currentTool(tester), MapTool.reveal);
      expect(find.byKey(const Key('fog-shape-rectangle')), findsOneWidget);
      expect(find.byKey(const Key('brush-size')), findsNothing);
      await pressKey(tester, LogicalKeyboardKey.keyC);
      expect(currentTool(tester), MapTool.cover);
      await pressKey(tester, LogicalKeyboardKey.keyV);
      expect(currentTool(tester), MapTool.move);
    });

    testWidgets('with the focus on a field the letters type and do not change the tool', (
      tester,
    ) async {
      await pumpTable(tester);
      await tester.tap(find.byKey(const Key('workbench-map-search')));
      await tester.pumpAndSettle();
      expect(textFieldHasFocus(), isTrue);
      await pressKey(tester, LogicalKeyboardKey.keyR);
      await pressKey(tester, LogicalKeyboardKey.keyC);
      expect(currentTool(tester), MapTool.move);

      await tester.tapAt(
        tester.getRect(find.byKey(const Key('map-canvas'))).topRight - const Offset(40, -40),
      );
      await tester.pumpAndSettle();
      expect(textFieldHasFocus(), isFalse);
      await pressKey(tester, LogicalKeyboardKey.keyR);
      expect(currentTool(tester), MapTool.reveal);
    });

    testWidgets('holding B pauses the table only once; ] does repeat', (tester) async {
      final output = FakeProjectorOutput();
      final container = await pumpTable(tester, output: output);
      await tester.tap(find.byKey(const Key('table-power')));
      await tester.pumpAndSettle();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyB);
      for (var i = 0; i < 4; i++) {
        await tester.sendKeyRepeatEvent(LogicalKeyboardKey.keyB);
      }
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyB);
      await tester.pumpAndSettle();
      expect(output.pauses, [true]);
      expect(container.read(tableProjectorProvider).paused, isTrue);

      await pressKey(tester, LogicalKeyboardKey.keyR);
      await useBrush(tester);
      String brush() => tester.widget<Text>(find.byKey(const Key('brush-size'))).data!;
      final sizes = {brush()};
      await tester.sendKeyDownEvent(LogicalKeyboardKey.bracketRight);
      await tester.pump();
      sizes.add(brush());
      await tester.sendKeyRepeatEvent(LogicalKeyboardKey.bracketRight);
      await tester.pump();
      sizes.add(brush());
      await tester.sendKeyUpEvent(LogicalKeyboardKey.bracketRight);
      await tester.pumpAndSettle();
      expect(sizes, hasLength(3));
    });

    testWidgets('"?" opens the shortcut sheet generated from the registry', (tester) async {
      await pumpTable(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.f1);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('table-shortcuts-sheet')), findsOneWidget);
      for (final shortcut in tableShortcuts) {
        expect(find.byKey(Key('table-shortcut-${shortcut.command.name}')), findsOneWidget);
      }
    });
  });
}
