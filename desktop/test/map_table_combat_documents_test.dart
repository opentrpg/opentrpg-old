import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/library/data/models.dart';

import '../../app/test/helpers/content_fakes.dart';
import 'map_table_combat_fixtures.dart';

void main() {
  testWidgets('Documents lists the PDFs, the recommended first, and opens one with its bar', (
    tester,
  ) async {
    final library = FakeLibraryRepository(
      documents: [
        makeDocument(),
        makeDocument(id: 'd2', title: 'La Mina Perdida', category: LibraryCategory.adventure),
      ],
      recommended: ['d2'],
    );
    await pumpCombatTable(tester, encounter: fightRepository(), library: library);

    await tester.tap(find.byKey(const Key('tool-rail-documents')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-documents')), findsOneWidget);
    final documents = tester.getRect(find.byKey(const Key('floating-documents')));
    expect(
      documents.top,
      greaterThan(tester.getRect(find.byKey(const Key('island-table'))).bottom),
    );
    expect(find.text('Recommended for the campaign'), findsOneWidget);
    final mina = tester.getTopLeft(find.byKey(const Key('documents-window-d2')));
    final rules = tester.getTopLeft(find.byKey(const Key('documents-window-d1')));
    expect(mina.dy, lessThan(rules.dy));

    await tester.enterText(find.byKey(const Key('documents-window-search')), 'mina');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('documents-window-d1')), findsNothing);

    await tester.tap(find.byKey(const Key('documents-window-d2')));
    await tester.pump();
    expect(find.byKey(const Key('documents-window-title')), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('documents-window-title'))).data,
      'La Mina Perdida',
    );
    expect(find.byKey(const Key('documents-window-next')), findsOneWidget);

    await tester.tap(find.byKey(const Key('library-pdf-search-open')));
    await tester.pump();
    expect(find.byKey(const Key('library-pdf-search-field')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('library-pdf-search-field')), 'goblin');
    await tester.pump();
    expect(find.byKey(const Key('library-pdf-search-status')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pump();
    expect(find.byKey(const Key('library-pdf-search-field')), findsNothing);
    await tester.sendKeyDownEvent(LogicalKeyboardKey.controlLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.controlLeft);
    await tester.pump();
    expect(find.byKey(const Key('library-pdf-search-field')), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byKey(const Key('library-pdf-search-field'))).controller!.text,
      isEmpty,
    );
    await tester.tap(find.byKey(const Key('library-pdf-search-close')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 600));

    await tester.tap(find.byKey(const Key('floating-documents-close')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tool-rail-documents')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(
      tester.widget<Text>(find.byKey(const Key('documents-window-title'))).data,
      'La Mina Perdida',
    );

    await tester.tap(find.byKey(const Key('documents-window-back')));
    await tester.pump();
    expect(find.byKey(const Key('documents-window-list')), findsOneWidget);
  });
}
