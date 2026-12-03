import 'package:material_ui/material_ui.dart' hide Page;

import 'helpers/combat_tabs.dart';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/character_fakes.dart';

import 'combat_fixtures.dart';

void main() {
  group('hit points', () {
    FakeCharactersRepository hpMaxRepo({bool overridden = false, bool isDm = true}) =>
        FakeCharactersRepository(
          isDm: isDm,
          characters: [
            makeCharacterJson(
              status: 'Active',
              combat: makeCombatJson(),
              overrides: [
                {'field': 'armorClass', 'value': 18, 'note': 'Escudo de la familia'},
                if (overridden) {'field': 'hitPointsMax', 'value': 40, 'note': 'Bendición'},
              ],
              overriddenFields: ['armorClass', if (overridden) 'hitPointsMax'],
            ),
          ],
        );

    testWidgets('tapping "/ max" saves the hitPointsMax override with the others', (tester) async {
      final repo = hpMaxRepo();
      await pumpCombat(tester, characters: repo, role: CampaignRole.dm);
      expect(find.byKey(const Key('override-hitPointsMax')), findsNothing);

      await tapCombat(tester, 'hp-max-edit');
      expect(find.text('Maximum HP'), findsWidgets);
      expect(find.byKey(const Key('hp-max-reset')), findsNothing);
      await tester.enterText(find.byKey(const Key('hp-max-field')), '35');
      await tapCombat(tester, 'hp-max-save');

      final overrides = repo.patches.single.overrides!;
      expect(
        [for (final o in overrides) (o.field, o.value)],
        [('armorClass', 18), ('hitPointsMax', 35)],
      );
      expect(overrides.first.note, 'Escudo de la familia');
      expect(repo.patches.single.toJson().keys, ['overrides']);
      expect(find.text('Maximum HP updated.'), findsOneWidget);
    });

    testWidgets('"Back to the calculation" removes the override and the mark is shown', (
      tester,
    ) async {
      final repo = hpMaxRepo(overridden: true);
      await pumpCombat(tester, characters: repo, role: CampaignRole.dm);
      expect(find.byKey(const Key('override-hitPointsMax')), findsOneWidget);

      await tapCombat(tester, 'hp-max-edit');
      await tapCombat(tester, 'hp-max-reset');
      final overrides = repo.patches.single.overrides!;
      expect([for (final o in overrides) o.field], ['armorClass']);
      expect(find.text('Maximum HP: back to the calculation.'), findsOneWidget);
    });

    testWidgets(
      'the player of an active character sends it to the DM; invalid values are not sent',
      (tester) async {
        final repo = hpMaxRepo(isDm: false);
        await pumpCombat(tester, characters: repo, role: CampaignRole.player);
        await tapCombat(tester, 'hp-max-edit');
        await tester.enterText(find.byKey(const Key('hp-max-field')), '0');
        await tapCombat(tester, 'hp-max-save');
        expect(find.text('Enter a number between 1 and 999.'), findsOneWidget);
        expect(repo.patches, isEmpty);

        await tester.enterText(find.byKey(const Key('hp-max-field')), '30');
        await tapCombat(tester, 'hp-max-save');
        expect(repo.patches.single.overrides!.last.value, 30);
        expect(find.text('Sent to the DM for approval'), findsOneWidget);
      },
    );

    testWidgets('without write permission "/ max" opens nothing', (tester) async {
      final repo = repoCombat(ownerUserId: 'p2');
      await pumpCombat(tester, characters: repo, role: CampaignRole.player);
      await tapCombat(tester, 'hp-max-edit');
      expect(find.byKey(const Key('hp-max-field')), findsNothing);
    });

    testWidgets(
      'at 0 HP a banner asks to note the saving throw and disappears on stabilizing or healing',
      (tester) async {
        final alive = repoCombat();
        await pumpCombat(tester, characters: alive);
        expect(find.byKey(const Key('death-save-banner')), findsNothing);

        await tester.pumpWidget(const SizedBox());
        final down = repoCombat(hp: 0, temp: 0);
        await pumpCombat(tester, characters: down);
        expect(find.byKey(const Key('death-save-banner')), findsOneWidget);
        expect(find.text('Note your death saving throw'), findsOneWidget);
        expect(
          tester.getTopLeft(find.byKey(const Key('death-save-banner'))).dy,
          greaterThanOrEqualTo(tester.getBottomLeft(find.byKey(const Key('hp-adjust'))).dy - 1),
        );
        expect(
          find.descendant(
            of: find.byKey(const Key('combat-status')),
            matching: find.byKey(const Key('death-save-banner')),
          ),
          findsOneWidget,
        );
        await tapCombat(tester, 'death-success-0');
        await tapCombat(tester, 'death-success-1');
        await tapCombat(tester, 'death-success-2');
        expect(find.byKey(const Key('death-save-banner')), findsNothing);
        expect(find.byKey(const Key('death-saves')), findsOneWidget);
      },
    );

    testWidgets('death saving throws only appear at 0 HP and are marked on tap', (tester) async {
      final alive = repoCombat();
      await pumpCombat(tester, characters: alive);
      expect(find.byKey(const Key('death-saves')), findsNothing);

      await tester.pumpWidget(const SizedBox());
      final down = repoCombat(hp: 0, temp: 0);
      await pumpCombat(tester, characters: down);
      expect(find.byKey(const Key('death-saves')), findsOneWidget);
      await tapCombat(tester, 'death-failure-0');
      expect(down.combatPatches.last.deathSaveFailures, 1);
      await tapCombat(tester, 'death-success-1');
      expect(down.combatPatches.last.deathSaveSuccesses, 2);

      await openHpSheet(tester);
      await tapCombat(tester, 'hp-plus');
      expect(down.combatPatches.last.hitPointsCurrent, 1);
      expect(down.combatPatches.last.deathSaveSuccesses, 0);
      expect(down.combatPatches.last.deathSaveFailures, 0);
      expect(find.byKey(const Key('death-saves')), findsNothing);
    });
  });
}
