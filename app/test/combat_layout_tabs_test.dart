import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/character_fakes.dart';
import 'helpers/combat_tabs.dart';

import 'combat_layout_fixtures.dart';

void main() {
  group('combat tabs', () {
    testWidgets('the status header stays in view on every tab', (tester) async {
      await layoutPump(tester, characters: layoutRepo());
      final header = find.byKey(const Key('combat-status'));
      for (final section in ['actions', 'spells', 'resources', 'status', 'more']) {
        await openCombatSection(tester, section);
        expect(header, findsOneWidget, reason: section);
        expect(find.byKey(const Key('hp-minus')), findsOneWidget, reason: section);
        expect(find.byKey(const Key('states-summary')), findsOneWidget, reason: section);
        expect(
          find.byKey(const Key('condition-add')),
          section == 'status' ? findsOneWidget : findsNothing,
          reason: section,
        );
        expect(
          find.descendant(of: header, matching: find.byKey(const Key('combat-stats-grid'))),
          findsNothing,
          reason: section,
        );
        expect(
          find.byKey(const Key('combat-stats-grid')),
          section == 'status' ? findsOneWidget : findsNothing,
          reason: section,
        );
        expect(layoutSelected(tester, section), isTrue, reason: section);
      }
      expect(find.byKey(const Key('rest-request-long')), findsOneWidget);
      expect(find.byKey(const Key('attack-roll-0')), findsNothing);
    });

    testWidgets('the hit point band is the same at any width', (tester) async {
      await layoutPump(tester, characters: layoutRepo());
      Rect rect(String key) => tester.getRect(find.byKey(Key(key)));
      for (final width in [820.0, 400.0]) {
        tester.view.physicalSize = Size(width, 7000);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('combat-status-wide')), findsNothing);
        expect(find.byKey(const Key('combat-status-narrow')), findsNothing);
        final hp = rect('combat-hp');
        final temp = rect('temp-hp');
        expect(hp.right <= temp.left, isTrue, reason: '$width');
        expect((hp.center.dy - temp.center.dy).abs(), lessThan(8), reason: '$width');
        final band = rect('combat-status');
        final bar = rect('hp-bar');
        expect(bar.top >= hp.bottom, isTrue, reason: '$width');
        expect(bar.width, greaterThan(band.width - 40), reason: '$width');
        final minus = rect('hp-minus');
        final plus = rect('hp-plus');
        expect(minus.top >= bar.bottom, isTrue, reason: '$width');
        expect((minus.center.dy - plus.center.dy).abs(), lessThan(1), reason: '$width');
        expect(minus.right <= rect('hp-amount').left, isTrue, reason: '$width');
        expect(rect('hp-amount').right <= plus.left, isTrue, reason: '$width');
        final states = rect('states-summary');
        expect(states.top >= minus.bottom, isTrue, reason: '$width');
        expect(rect('states-add').right <= band.right, isTrue, reason: '$width');
        expect(find.byKey(const Key('conditions-card')), findsNothing);
        expect(band.height, lessThanOrEqualTo(190), reason: '$width');
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(const SizedBox());
      final down = FakeCharactersRepository(
        characters: [
          makeCharacterJson(
            status: 'Active',
            hitPointsCurrent: 0,
            temporaryHitPoints: 0,
            combat: makeCombatJson(),
          ),
        ],
      );
      await layoutPump(tester, characters: down);
      tester.view.physicalSize = const Size(400, 7000);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('hp-bar')), findsNothing);
      final hp = rect('combat-hp');
      final saves = rect('death-saves');
      expect(saves.top >= hp.bottom, isTrue);
      expect(saves.bottom <= rect('hp-minus').top, isTrue);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the last chosen tab is remembered per character', (tester) async {
      final prefs = await layoutPump(tester, characters: layoutRepo());
      expect(layoutSelected(tester, 'actions'), isTrue);

      await openCombatSection(tester, 'resources');
      expect(prefs.getString('character.ch1.combatSection'), 'resources');

      await tester.pumpWidget(const SizedBox());
      await layoutPump(tester, characters: layoutRepo(), prefs: prefs);
      expect(layoutSelected(tester, 'resources'), isTrue);
      expect(find.byKey(const Key('resource-r1-pips')), findsOneWidget);
    });

    testWidgets('a tab without content loses its chip and goes back to Actions', (tester) async {
      SharedPreferences.setMockInitialValues({
        'character.ch1.mainView': 'combat',
        'character.ch1.combatSection': 'spells',
      });
      final prefs = await SharedPreferences.getInstance();
      await layoutPump(
        tester,
        prefs: prefs,
        characters: layoutRepo(
          combat: makeCombatJson(spellSlots: const [], resources: const []),
        ),
      );
      expect(find.byKey(const Key('combat-tab-spells')), findsNothing);
      expect(find.byKey(const Key('combat-tab-resources')), findsNothing);
      expect(find.byKey(const Key('combat-tab-more')), findsOneWidget);
      expect(layoutSelected(tester, 'actions'), isTrue);
      expect(find.byKey(const Key('attack-roll-0')), findsOneWidget);
    });
  });
}
