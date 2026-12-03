import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/content/content_visibility.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/lore/data/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/content_fakes.dart';

import 'lore_maps_library_data_fixtures.dart';
import 'lore_maps_library_fixtures.dart';

void main() {
  group('lore: entry', () {
    testWidgets('the player does not see the edit button', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/lore/l1',
        lore: FakeLoreRepository(entries: loreEntries, content: loreContent),
      );
      expect(find.byKey(const Key('lore-title')), findsOneWidget);
      expect(find.text('Un valle frío.'), findsOneWidget);
      expect(find.byKey(const Key('lore-edit')), findsNothing);
      expect(find.byKey(const Key('lore-delete')), findsNothing);
      expect(find.byKey(const Key('lore-dm-badge')), findsNothing);
    });

    testWidgets('a player gets 404 on a DM-only entry', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/lore/l2',
        lore: FakeLoreRepository(entries: loreEntries, content: loreContent),
      );
      expect(find.text('The content does not exist or you have no access.'), findsOneWidget);
    });

    testWidgets('the DM sees edit, delete and the badge', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/lore/l2',
        role: CampaignRole.dm,
        lore: FakeLoreRepository(entries: loreEntries, content: loreContent, isDm: true),
      );
      expect(find.byKey(const Key('lore-edit')), findsOneWidget);
      expect(find.byKey(const Key('lore-delete')), findsOneWidget);
      expect(find.byKey(const Key('lore-dm-badge')), findsOneWidget);
    });

    testWidgets('[[slug]] renders as a link and navigates to the entry', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/lore/l2',
        role: CampaignRole.dm,
        lore: FakeLoreRepository(entries: loreEntries, content: loreContent, isDm: true),
      );
      await tester.tapOnText(find.textRange.ofSubstring('Valle del Norte'));
      await tester.pumpAndSettle();
      expect(find.text('Un valle frío.'), findsOneWidget);
    });

    testWidgets('a link to a missing entry warns', (tester) async {
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/lore/l2',
        role: CampaignRole.dm,
        lore: FakeLoreRepository(entries: loreEntries, content: loreContent, isDm: true),
      );
      await tester.tapOnText(find.textRange.ofSubstring('nadie-conocido'));
      await tester.pumpAndSettle();
      expect(find.text('There is no entry "nadie-conocido".'), findsOneWidget);
    });
  });

  group('lore: editor', () {
    testWidgets('the DM creates an entry with a [[slug]] preview', (tester) async {
      final repository = FakeLoreRepository(
        entries: [makeLore(id: 'l1', title: 'Valle del Norte')],
        isDm: true,
      );
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1',
        role: CampaignRole.dm,
        lore: repository,
      );
      await openGeneralSection(tester, 'lore');
      await tester.tap(find.byKey(const Key('lore-new')));
      await tester.pumpAndSettle();

      await tester.enterText(find.byKey(const Key('lore-field-title')), 'La Torre');
      await tester.enterText(
        find.byKey(const Key('lore-field-content')),
        'Se ve desde el [[valle-del-norte]].',
      );
      await tester.tap(find.byKey(const Key('lore-tab-preview')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('lore-preview')), findsOneWidget);
      expect(find.textContaining('Valle del Norte'), findsOneWidget);
      expect(find.textContaining('[['), findsNothing);

      await tester.tap(find.byKey(const Key('lore-tab-edit')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('lore-save')));
      await tester.pumpAndSettle();

      final draft = repository.created.single;
      expect(draft.title, 'La Torre');
      expect(draft.category, LoreCategory.note);
      expect(draft.visibility, ContentVisibility.players);
      expect(draft.contentMarkdown, 'Se ve desde el [[valle-del-norte]].');
      expect(find.text('La Torre'), findsOneWidget);
    });

    testWidgets('the title is required', (tester) async {
      final repository = FakeLoreRepository(isDm: true);
      await pumpLoreMapsLibraryApp(
        tester,
        location: '/campaigns/c1/lore/new',
        role: CampaignRole.dm,
        lore: repository,
      );
      await tester.tap(find.byKey(const Key('lore-save')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a title.'), findsOneWidget);
      expect(repository.created, isEmpty);
    });

    testWidgets('a player cannot open the editor', (tester) async {
      await pumpLoreMapsLibraryApp(tester, location: '/campaigns/c1/lore/new');
      expect(find.text('Only the GM can edit the lore.'), findsOneWidget);
      expect(find.byKey(const Key('lore-save')), findsNothing);
    });
  });
}
