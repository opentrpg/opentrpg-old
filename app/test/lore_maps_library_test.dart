import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/markdown_view.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/lore/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/content_fakes.dart';

import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('lore: list', () {
    testWidgets('a player only sees what the repository returns: no badge and no create button', (
      tester,
    ) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        lore: FakeLoreRepository(entries: shownLore, isDm: false),
      );
      await openGeneralSection(tester, 'lore');

      expect(find.text('Valle del Norte'), findsOneWidget);
      expect(find.text('Reina Mara'), findsOneWidget);
      expect(find.text('Secreto del Culto'), findsNothing);
      expect(find.text('GM only'), findsNothing);
      expect(find.byKey(const Key('lore-new')), findsNothing);
      expect(find.byKey(const Key('lore-group-Region')), findsOneWidget);
      expect(find.text('Regions'), findsOneWidget);
      expect(find.text('NPCs'), findsOneWidget);
    });

    testWidgets('a player sees no badge even if the server sent a hidden entry', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        lore: FakeLoreRepository(entries: shownLore, isDm: true),
      );
      await openGeneralSection(tester, 'lore');
      expect(find.byKey(const Key('lore-dm-badge-l2')), findsNothing);
      expect(find.byKey(const Key('lore-new')), findsNothing);
    });

    testWidgets('the DM sees hidden entries with the "Solo DM" badge and can create', (
      tester,
    ) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        role: CampaignRole.dm,
        lore: FakeLoreRepository(entries: shownLore, isDm: true),
      );
      await openGeneralSection(tester, 'lore');

      expect(find.text('Secreto del Culto'), findsOneWidget);
      expect(find.byKey(const Key('lore-dm-badge-l2')), findsOneWidget);
      expect(find.byKey(const Key('lore-dm-badge-l1')), findsNothing);
      expect(find.text('GM only'), findsOneWidget);
      expect(find.byKey(const Key('lore-new')), findsOneWidget);
    });

    testWidgets('search filters by title locally', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        lore: FakeLoreRepository(entries: shownLore),
      );
      await openGeneralSection(tester, 'lore');

      await tester.enterText(find.byKey(const Key('lore-search')), 'mara');
      await tester.pumpAndSettle();
      expect(find.text('Reina Mara'), findsOneWidget);
      expect(find.text('Valle del Norte'), findsNothing);

      await tester.enterText(find.byKey(const Key('lore-search')), 'zzz');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lore-empty')), findsOneWidget);
    });

    testWidgets('category chips count the entries and the search folds accents', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        lore: FakeLoreRepository(entries: shownLore, isDm: true),
        role: CampaignRole.dm,
      );
      await openGeneralSection(tester, 'lore');
      expect(find.text('All 3'), findsOneWidget);

      await tester.tap(find.byKey(const Key('lore-filter-Npc')));
      await tester.pumpAndSettle();
      expect(find.text('Reina Mara'), findsOneWidget);
      expect(find.text('Valle del Norte'), findsNothing);

      await tester.tap(find.byKey(const Key('lore-filter-all')));
      await tester.enterText(find.byKey(const Key('lore-search')), 'VALLÉ');
      await tester.pumpAndSettle();
      expect(find.text('Valle del Norte'), findsOneWidget);
      expect(find.text('All 1'), findsOneWidget);
    });

    testWidgets('with no entries the player sees a notice', (tester) async {
      await pumpLoreMapsLibraryApp(tester, location: '/campaigns/c1');
      await openGeneralSection(tester, 'lore');
      expect(find.text('The GM has not published any lore yet'), findsOneWidget);
    });

    test('groupLore groups by category in order and respects sortOrder', () {
      final grouped = groupLore([
        makeLore(id: 'a', title: 'B', category: LoreCategory.npc),
        makeLore(id: 'b', title: 'A', category: LoreCategory.npc),
        makeLore(id: 'c', title: 'Mundo', category: LoreCategory.world),
      ]);
      expect(grouped.keys, [LoreCategory.world, LoreCategory.npc]);
      expect([for (final e in grouped[LoreCategory.npc]!) e.title], ['A', 'B']);
    });
  });

  group('markdown', () {
    test('expandWikiLinks turns [[slug]] and [[slug|text]] into lore: links', () {
      expect(
        expandWikiLinks('Ve a [[valle-norte]] o [[valle-norte|el valle]].'),
        'Ve a [valle-norte](lore:valle-norte) o [el valle](lore:valle-norte).',
      );
      expect(
        expandWikiLinks('[[valle-norte]]', titles: {'valle-norte': 'Valle del Norte'}),
        '[Valle del Norte](lore:valle-norte)',
      );
      expect(expandWikiLinks('sin enlaces [x] y [[ ]]'), 'sin enlaces [x] y [[ ]]');
    });

    test('loreSlugOfHref only recognises lore: links', () {
      expect(loreSlugOfHref('lore:valle-norte'), 'valle-norte');
      expect(loreSlugOfHref('lore:${Uri.encodeComponent('mi entrada')}'), 'mi entrada');
      expect(loreSlugOfHref('https://example.com'), isNull);
      expect(loreSlugOfHref(null), isNull);
    });

    testWidgets('the viewer renders the link and reports the slug when tapped', (tester) async {
      String? tapped;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [fakeImageLoaderOverride()],
          child: MaterialApp(
            home: Scaffold(
              body: MarkdownView(
                data: 'Texto con **negrita** y un enlace a [[valle-norte]].',
                titles: const {'valle-norte': 'Valle del Norte'},
                onLoreLink: (slug) => tapped = slug,
              ),
            ),
          ),
        ),
      );
      expect(find.textContaining('Texto con'), findsOneWidget);
      expect(find.textContaining('[['), findsNothing);
      await tester.tapOnText(find.textRange.ofSubstring('Valle del Norte'));
      expect(tapped, 'valle-norte');
    });
  });
}
