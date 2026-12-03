import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_dnd5e/catalog/ui/class_detail_page.dart';
import 'package:opentrpg_dnd5e/catalog/ui/spell_detail_page.dart';

import 'helpers/catalog_fakes.dart';
import 'catalog_fixtures.dart';

void main() {
  group('detail', () {
    testWidgets('the spell shows its description by paragraphs and higher levels', (tester) async {
      await tester.pumpWidget(
        scopeCatalog(
          repositoryCatalog(),
          const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: SpellDetailPage(index: 'fireball'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('A bright streak flashes from your pointing finger.'), findsOneWidget);
      expect(find.text('The fire spreads around corners.'), findsOneWidget);
      expect(find.text('At higher levels'), findsOneWidget);
      expect(find.text('Level 3 · Evocation'), findsOneWidget);
      expect(
        find.textContaining('V, S, M (a tiny ball of bat guano and sulfur)', findRichText: true),
        findsOneWidget,
      );
      expect(find.textContaining('Sorcerer, Wizard', findRichText: true), findsOneWidget);
    });
    testWidgets('a missing spell shows the not found error', (tester) async {
      await tester.pumpWidget(
        scopeCatalog(
          repositoryCatalog(),
          const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: SpellDetailPage(index: 'nope'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('This compendium entry was not found.'), findsOneWidget);
    });
    testWidgets('the class table shows the level 1 slots', (tester) async {
      await tester.pumpWidget(
        scopeCatalog(
          repositoryCatalog(),
          const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: ClassDetailPage(index: 'wizard'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.descendant(of: find.byKey(const Key('fact-Hit die')), matching: find.text('d6')),
        findsOneWidget,
      );
      expect(tester.widget<Text>(find.byKey(const Key('slot-1-1'))).data, '2');
      expect(tester.widget<Text>(find.byKey(const Key('slot-2-1'))).data, '3');
      expect(
        find.descendant(
          of: find.byKey(const Key('fact-Saving throws')),
          matching: find.text('Intelligence, Wisdom'),
        ),
        findsOneWidget,
      );
    });
    testWidgets('the class features expand with their description', (tester) async {
      await tester.pumpWidget(
        scopeCatalog(
          repositoryCatalog(),
          const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: ClassDetailPage(index: 'wizard'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final feature = find.byKey(const Key('feature-1-arcane-recovery'));
      await tester.scrollUntilVisible(feature, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(feature);
      await tester.pumpAndSettle();

      expect(find.text('You can regain some spell slots.'), findsOneWidget);
    });
    testWidgets('the subclass shows its features grouped by level', (tester) async {
      final repository = FakeCatalogRepository(classDetails: {'fighter': fighterDetailCatalog()});
      await tester.pumpWidget(
        scopeCatalog(
          repository,
          const MaterialApp(
            localizationsDelegates: CoreLocalizations.localizationsDelegates,
            home: ClassDetailPage(index: 'fighter'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('subclass-champion')));
      await tester.pumpAndSettle();

      expect(find.text('Level 2'), findsOneWidget);
      expect(find.text('Level 3'), findsOneWidget);
      expect(find.text('Bonus Proficiency'), findsOneWidget);
      expect(find.text('Improved Critical'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Level 2')).dy,
        lessThan(tester.getTopLeft(find.text('Level 3')).dy),
      );

      await tester.tap(find.text('Bonus Proficiency'));
      await tester.pumpAndSettle();
      expect(find.text('You gain proficiency in one skill.'), findsOneWidget);
    });
  });
}
