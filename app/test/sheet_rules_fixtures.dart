import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';

CharacterDetail sheetRulesCharacter({
  Map<String, dynamic> sheetExtra = const {},
  Map<String, dynamic> breakdowns = const {},
  List<Map<String, dynamic>> resistances = const [],
}) => CharacterDetail.fromJson(
  makeCharacterJson(
    status: 'Active',
    sheetExtra: sheetExtra,
    breakdowns: breakdowns,
    resistances: resistances,
  ),
);

Future<void> pumpSheetTab(WidgetTester tester, Widget tab) async {
  tester.view.physicalSize = const Size(800, 5000);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(body: tab),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> tapSheetRules(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}
