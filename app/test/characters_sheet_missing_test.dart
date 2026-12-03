import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/character_tab.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_core/core/theme/icon_label.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('detailed sheet', () {
    testWidgets('the sheet warns about unavailable content and names what is missing', (
      tester,
    ) async {
      final repository = FakeCharactersRepository(
        characters: [
          {
            ...makeCharacterJson(
              classes: [
                {
                  'classIndex': 'fighter',
                  'className': 'Fighter',
                  'level': 3,
                  'subclassIndex': 'cavaliere',
                  'catalogMissing': true,
                },
              ],
              spells: [
                {
                  'spellIndex': 'rayo-ejemplo',
                  'classIndex': 'fighter',
                  'isPrepared': true,
                  'alwaysPrepared': false,
                  'catalogMissing': true,
                },
              ],
            ),
            'raceCatalogMissing': true,
            'catalogMissing': true,
          },
        ],
      );
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      expect(find.byKey(const Key('catalog-missing')), findsOneWidget);
      expect(find.text('Content unavailable'), findsOneWidget);
      final tooltip = tester.widget<Tooltip>(
        find.ancestor(of: find.byKey(const Key('catalog-missing')), matching: find.byType(Tooltip)),
      );
      expect(tooltip.message, contains('class or subclass, race, spells'));
      expect(tooltip.message, isNot(contains('background')));
    });

    testWidgets('without missing content there is no warning', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      expect(find.byKey(const Key('catalog-missing')), findsNothing);
    });

    test('CharacterDetail reads the catalogMissing flags', () {
      final detail = CharacterDetail.fromJson({
        ...makeCharacterJson(),
        'backgroundCatalogMissing': true,
        'catalogMissing': true,
      });
      expect(detail.backgroundCatalogMissing, isTrue);
      expect(detail.raceCatalogMissing, isFalse);
      expect(detail.missingContent, [MissingContent.background]);

      final generic = CharacterDetail.fromJson({...makeCharacterJson(), 'catalogMissing': true});
      expect(generic.missingContent, [MissingContent.content]);
      expect(CharacterDetail.fromJson(makeCharacterJson()).missingContent, isEmpty);
    });

    testWidgets('combat is the first tab, without a view switch', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      expect(find.text('Detallado'), findsNothing);
      expect(find.byKey(const Key('view-mode')), findsNothing);
      expect(find.byKey(const Key('tab-combat')), findsOneWidget);
      expect(
        tester.getTopLeft(find.byKey(const Key('tab-combat'))).dx,
        lessThan(tester.getTopLeft(find.byKey(const Key('tab-detail'))).dx),
      );
      expect(find.byKey(const Key('dice-fab')), findsOneWidget);
    });

    testWidgets('the sheet has two main tabs and detail holds the six subtabs', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      final main = tester.widget<TabBar>(find.byKey(const Key('character-tabs')));
      expect([for (final t in main.tabs) (t as IconTab).text], ['Combat', 'Detail']);
      final detail = tester.widget<TabBar>(find.byKey(const Key('character-detail-tabs')));
      expect(
        [for (final t in detail.tabs) (t as IconTab).text],
        ['Summary', 'Skills', 'Traits', 'Spells', 'Inventory', 'Notes'],
      );
      expect(detail.controller!.index, 0);
      expect(find.byKey(const Key('tab-session')), findsNothing);
      for (final (key, text) in [
        ('tab-combat', 'Combat'),
        ('tab-detail', 'Detail'),
        ('tab-summary', 'Summary'),
        ('tab-inventory', 'Inventory'),
      ]) {
        final tab = find.byKey(Key(key));
        final icon = find.descendant(of: tab, matching: find.byType(AppIcon));
        final label = find.descendant(of: tab, matching: find.text(text));
        expect(tester.getRect(icon).right, lessThan(tester.getRect(label).left), reason: key);
      }
    });

    testWidgets('detail remembers the subtab when going through combat and back', (tester) async {
      final repository = FakeCharactersRepository(characters: [makeCharacterJson()]);
      await pumpCharactersApp(tester, characters: repository, location: '/characters/ch1');

      await openDetailTab(tester, 'tab-traits');
      await tapAndSettle(tester, find.byKey(const Key('tab-combat')));
      expect(find.byKey(const Key('combat-view')), findsOneWidget);
      expect(find.byKey(const Key('character-detail-tabs')), findsNothing);

      await tapAndSettle(tester, find.byKey(const Key('tab-detail')));
      final detail = tester.widget<TabBar>(find.byKey(const Key('character-detail-tabs')));
      expect(detail.controller!.index, CharacterTab.detailTabs.indexOf(CharacterTab.traits));
    });
  });
}
