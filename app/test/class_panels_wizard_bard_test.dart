import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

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

    testWidgets('the spellbook counts the prepared spells as the prepare screen does', (
      tester,
    ) async {
      Map<String, dynamic> spell(
        String index,
        int level, {
        bool prepared = true,
        bool always = false,
      }) => {
        'spellIndex': index,
        'classIndex': 'wizard',
        'spellName': index,
        'spellLevel': level,
        'isPrepared': prepared,
        'alwaysPrepared': always,
      };
      final repo = panelsRepo(
        wizardClasses,
        [wizardJson()],
        spells: [
          spell('light', 0),
          spell('fire-bolt', 0),
          spell('magic-missile', 1),
          spell('shield', 1),
          spell('detect-magic', 1, prepared: false),
          spell('bless', 1, always: true),
        ],
        spellcasting: const [
          {
            'classIndex': 'wizard',
            'ability': 'int',
            'saveDc': 13,
            'attackBonus': 5,
            'preparedMax': 6,
          },
        ],
      );
      await pumpClassPanels(tester, characters: repo);
      expect(textClassPanels(tester, 'spellbook-prepared-count'), '2 of 6 prepared');
      expect(find.byKey(const Key('spellbook-prepared-magic-missile')), findsOneWidget);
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
      expect(find.textContaining('(LEVEL 9)'), findsOneWidget);
      expect(find.text('2 / 3 uses'), findsNWidgets(2));
      expect(find.byKey(const Key('song-of-rest-die')), findsOneWidget);
      await tapClassPanels(tester, 'cutting-words-use');
      expect(repo.runs.single.row, 'cutting-words');
      expect(repo.runs.single.params, isEmpty);
    });

    testWidgets('Bardic Inspiration spends a use and rolls its die; Song of Rest only rolls', (
      tester,
    ) async {
      final repo = panelsRepo(bardClasses, [bardJson()]);
      repo.results = const [PanelEffectResult(kind: 'die', value: 1, dice: 'd8')];
      await pumpClassPanels(tester, characters: repo, face: 6);
      await tapClassPanels(tester, 'bardic-inspiration-use');
      expect(repo.runs.single.row, 'bardic-inspiration');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '6');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('song-of-rest-use')), findsNothing);
      await tapClassPanels(tester, 'song-of-rest-roll');
      expect(repo.runs, hasLength(1));
    });

    testWidgets('whoever is neither owner nor DM sees the panel without acting', (tester) async {
      final repo = panelsRepo(bardClasses, [bardJson()], ownerUserId: 'p2');
      await pumpClassPanels(tester, characters: repo);
      expect(enabledClassPanels(tester, 'cutting-words-use'), isFalse);
    });
  });
}
