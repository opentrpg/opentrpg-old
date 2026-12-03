import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'class_panel_renderer_fixtures.dart' show bardJson, wizardJson;
import 'class_panels_fixtures.dart';
import 'class_panels_six_fixtures.dart';
import 'combat_server_panels_fixtures.dart';
import 'helpers/catalog_fakes.dart';

void main() {
  group('wizard from the server panel', () {
    testWidgets('the spellbook lists the spells and Arcane Recovery posts the levels', (
      tester,
    ) async {
      final repo = panelsRepo(wizardClasses, [wizardJson()], spellSlots: spentSlots);
      final catalog = FakeCatalogRepository(
        spellDetails: {
          'magic-missile': const SpellDetail(
            index: 'magic-missile',
            name: 'Magic Missile',
            level: 1,
          ),
        },
      );
      await pumpClassPanels(tester, characters: repo, catalog: catalog);
      expect(find.byKey(const Key('class-panel-wizard')), findsOneWidget);
      expect(find.text('Magic Missile'), findsOneWidget);
      await tapClassPanels(tester, 'spellbook-item-magic-missile');
      expect(find.byType(Scaffold), findsWidgets);
      Navigator.of(tester.element(find.byType(Scaffold).last)).pop();
      await tester.pumpAndSettle();

      await tapClassPanels(tester, 'arcane-recovery-use');
      await tapClassPanels(tester, 'arcane-level-2-plus');
      await tapClassPanels(tester, 'arcane-confirm');
      expect(repo.runs.single.classIndex, 'wizard');
      expect(repo.runs.single.row, 'arcane-recovery');
      expect(repo.runs.single.params, {
        'slotLevels': [2],
      });
    });

    testWidgets('a spent Arcane Recovery stays disabled', (tester) async {
      final repo = panelsRepo(wizardClasses, [wizardJson(recovery: false)]);
      await pumpClassPanels(tester, characters: repo);
      expect(enabledClassPanels(tester, 'arcane-recovery-use'), isFalse);
    });
  });

  group('bard from the server panel', () {
    testWidgets('inspiration shows its die and uses; Cutting Words spends one', (tester) async {
      final repo = panelsRepo(bardClasses, [bardJson()]);
      await pumpClassPanels(tester, characters: repo);
      expect(find.textContaining('(level 9)'), findsOneWidget);
      expect(find.text('2 / 3 uses'), findsOneWidget);
      expect(find.byKey(const Key('song-of-rest-die')), findsOneWidget);
      await tapClassPanels(tester, 'cutting-words-use');
      expect(repo.runs.single.row, 'cutting-words');
      expect(repo.runs.single.params, isEmpty);
    });

    testWidgets('whoever is neither owner nor DM sees the panel without acting', (tester) async {
      final repo = panelsRepo(bardClasses, [bardJson()], ownerUserId: 'p2');
      await pumpClassPanels(tester, characters: repo);
      expect(enabledClassPanels(tester, 'cutting-words-use'), isFalse);
    });
  });
}
