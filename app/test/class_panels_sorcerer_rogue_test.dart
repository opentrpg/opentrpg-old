import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/feature_detail_page.dart';

import 'class_panel_renderer_fixtures.dart' show rogueJson, sorcererJson;
import 'class_panels_fixtures.dart';
import 'class_panels_six_fixtures.dart';
import 'combat_server_panels_fixtures.dart';
import 'helpers/catalog_fakes.dart';

const _slots = [
  {'level': 1, 'max': 4, 'used': 2},
  {'level': 2, 'max': 2, 'used': 0},
];

void main() {
  group('sorcerer from the server panel', () {
    testWidgets('points to slot and slot to points post the chosen level', (tester) async {
      final repo = panelsRepo(sorcererClasses, [sorcererJson(used: 0)], spellSlots: _slots);
      await pumpClassPanels(tester, characters: repo);
      expect(textClassPanels(tester, 'sorcery-points-uses'), '3 / 3 uses');
      await tapClassPanels(tester, 'create-spell-slot-use');
      await tapClassPanels(tester, 'create-spell-slot-level-1');
      expect(repo.runs.single.classIndex, 'sorcerer');
      expect(repo.runs.single.row, 'create-spell-slot');
      expect(repo.runs.single.params, {'slotLevel': 1});

      await tapClassPanels(tester, 'convert-spell-slot-use');
      expect(enabledChip(tester, 'convert-spell-slot-level-1'), isFalse);
    });

    testWidgets('Font of Magic opens its feature and the metamagic options are listed', (
      tester,
    ) async {
      final repo = panelsRepo(sorcererClasses, [sorcererJson()], spellSlots: _slots);
      final catalog = FakeCatalogRepository(
        featureDetails: const {
          'font-of-magic': Feature(
            index: 'font-of-magic',
            name: 'Font of Magic',
            classIndex: 'sorcerer',
            level: 2,
            description: ['A deep wellspring of magic within yourself.'],
          ),
        },
      );
      await pumpClassPanels(tester, characters: repo, catalog: catalog);
      expect(find.text('Quickened Spell'), findsOneWidget);
      await tapClassPanels(tester, 'feature-info-font-of-magic');
      expect(find.byType(FeatureDetailPage), findsOneWidget);
      expect(find.textContaining('deep wellspring'), findsOneWidget);
    });

    testWidgets('a rollTables row lists the server tables as buttons and looks up the result', (
      tester,
    ) async {
      final repo = panelsRepo(sorcererClasses, [sorcererJson()], spellSlots: _slots);
      final catalog = FakeCatalogRepository(
        rollTableList: const [
          RollTable(
            key: 'surge-example',
            name: 'Wild surge',
            dice: 'd100',
            classIndex: 'sorcerer',
            subclassIndex: 'pack-chispa',
            entries: [
              RollTableEntry(from: 1, to: 50, text: 'Low effect.'),
              RollTableEntry(from: 51, to: 100, text: 'High effect.'),
            ],
          ),
          RollTable(key: 'other', name: 'Other', dice: 'd4', subclassIndex: 'other'),
        ],
      );
      await pumpClassPanels(tester, characters: repo, catalog: catalog);
      expect(find.byKey(const Key('roll-table-open-other')), findsNothing);
      await tapClassPanels(tester, 'roll-table-open-surge-example');
      await tester.enterText(find.byKey(const Key('roll-table-input')), '00');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byKey(const Key('roll-table-result')),
          matching: find.text('High effect.'),
        ),
        findsOneWidget,
      );
    });

    testWidgets('a table missing from the catalog shows a message instead of a sheet', (
      tester,
    ) async {
      final repo = panelsRepo(sorcererClasses, [sorcererJson()], spellSlots: _slots);
      final catalog = FakeCatalogRepository(rollTableList: const []);
      await pumpClassPanels(tester, characters: repo, catalog: catalog);
      await tapClassPanels(tester, 'roll-table-open-surge-example');
      expect(find.byKey(const Key('roll-table-input')), findsNothing);
      expect(find.textContaining('is not in the catalog'), findsOneWidget);
    });
  });

  group('rogue from the server panel', () {
    testWidgets('Sneak Attack rolls its dice and the critical doubles them', (tester) async {
      final repo = panelsRepo(rogueClasses, [rogueJson()]);
      await pumpClassPanels(tester, characters: repo, face: 4);
      expect(find.byKey(const Key('cunning-action-text')), findsOneWidget);
      await tapClassPanels(tester, 'sneak-attack-roll');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '12');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await tapClassPanels(tester, 'sneak-attack-critical');
      await tapClassPanels(tester, 'sneak-attack-roll');
      expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '24');
    });
  });
}
