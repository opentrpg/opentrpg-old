import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'spell_preparation_fixtures.dart';

void main() {
  group('prepare spells', () {
    testWidgets('it waits in To do, opens only when asked and back returns to My session', (
      tester,
    ) async {
      final (characters: _, hub: _, :router) = await pumpPrepare(tester, open: false);
      expect(locationOf(router), '/campaigns/c1/player');
      expect(find.byKey(const Key('todo-prepare-spells:ch1')), findsOneWidget);

      await tapPrepareKey(tester, prepareTodo);
      expect(locationOf(router), prepareRoute);
      expect(find.byKey(const Key('prepare-spells')), findsOneWidget);
      expect(find.text('After the long rest'), findsOneWidget);
      expect(find.byKey(const Key('wizard-close')), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), '/campaigns/c1/player');
      expect(find.byKey(const Key('todo-prepare-spells:ch1')), findsOneWidget);
    });

    testWidgets('without a pending preparation there is nothing to do', (tester) async {
      final (characters: _, hub: _, :router) = await pumpPrepare(
        tester,
        character: prepareCleric(),
      );
      expect(locationOf(router), '/campaigns/c1/player');
      expect(find.byKey(const Key('todo-tray')), findsNothing);
    });

    testWidgets('a character.updated that activates it adds it to To do without opening it', (
      tester,
    ) async {
      final (:characters, :hub, :router) = await pumpPrepare(tester, character: prepareCleric());
      characters.setSpellPreparationPending('ch1');
      hub.emit(const CharacterUpdated(campaignId: 'c1', characterId: 'ch1'));
      await tester.pumpAndSettle();

      expect(locationOf(router), '/campaigns/c1/player');
      expect(find.byKey(const Key('todo-prepare-spells:ch1')), findsOneWidget);
    });

    testWidgets('with a pending level both wait in To do', (tester) async {
      final (characters: _, hub: _, :router) = await pumpPrepare(
        tester,
        open: false,
        character: makeCharacterJson(
          status: 'Active',
          combat: makeCombatJson(),
          pendingLevelUpTo: 2,
          spellPreparationPending: true,
          spellPreparationReason: 'LevelUp',
        ),
      );
      expect(locationOf(router), '/campaigns/c1/player');
      expect(find.byKey(const Key('todo-level-up:ch1:2')), findsOneWidget);
      expect(find.byKey(const Key('todo-prepare-spells:ch1')), findsOneWidget);
    });

    testWidgets('keeping yesterday calls keep and closes the screen', (tester) async {
      final (:characters, hub: _, :router) = await pumpPrepare(
        tester,
        preparation: makePreparationJson(prepared: ['bless']),
      );
      expect(find.byKey(const Key('prepare-keep')), findsOneWidget);

      await tapPrepareKey(tester, 'prepare-keep');

      expect(characters.keepCalls, 1);
      expect(characters.prepareBodies, isEmpty);
      expect(locationOf(router), '/campaigns/c1/player');
      expect(find.byKey(const Key('prepare-spells')), findsNothing);
    });

    testWidgets('without canKeep there is no button and the reason is explained', (tester) async {
      await pumpPrepare(
        tester,
        preparation: makePreparationJson(
          canKeep: false,
          keepProblem: 'Ahora puedes preparar como máximo 2 conjuros de Cleric y tienes 3.',
        ),
      );
      expect(find.byKey(const Key('prepare-keep')), findsNothing);
      expect(find.byKey(const Key('prepare-keep-problem')), findsOneWidget);
      expect(find.textContaining('tienes 3'), findsOneWidget);
    });

    testWidgets('counter and limit: it does not go past the maximum', (tester) async {
      await pumpPrepare(tester, preparation: makePreparationJson(max: 2, prepared: ['bless']));
      expect(find.text('1 of 2'), findsOneWidget);
      expect(prepareBox(tester, 'prepare-spell-bless').value, isTrue);

      await tapPrepareKey(tester, 'prepare-spell-cure-wounds');
      expect(find.text('2 of 2'), findsOneWidget);
      expect(prepareBox(tester, 'prepare-spell-guiding-bolt').onChanged, isNull);
      await tapPrepareKey(tester, 'prepare-spell-bless');
      expect(find.text('1 of 2'), findsOneWidget);
      expect(prepareBox(tester, 'prepare-spell-guiding-bolt').onChanged, isNotNull);
    });

    testWidgets('Prepare is only enabled with 1..max and sends every class', (tester) async {
      final (:characters, hub: _, :router) = await pumpPrepare(tester);
      FilledButton confirm() =>
          tester.widget<FilledButton>(find.byKey(const Key('prepare-confirm')));
      expect(confirm().onPressed, isNull);

      await tapPrepareKey(tester, 'prepare-spell-cure-wounds');
      await tapPrepareKey(tester, 'prepare-spell-bless');
      expect(confirm().onPressed, isNotNull);

      await tapPrepareKey(tester, 'prepare-confirm');

      expect(characters.prepareBodies, [
        {
          'cleric': ['cure-wounds', 'bless'],
        },
      ]);
      expect(locationOf(router), '/campaigns/c1/player');
    });

    testWidgets('search and filters by level and category', (tester) async {
      await pumpPrepare(
        tester,
        preparation: makePreparationJson(
          max: 5,
          candidates: [
            makePreparationSpellJson('cure-wounds', 'Cure Wounds', category: 'Healing'),
            makePreparationSpellJson('bless', 'Bless', category: 'Buff'),
            makePreparationSpellJson(
              'spiritual-weapon',
              'Spiritual Weapon',
              level: 2,
              category: 'Damage',
            ),
          ],
        ),
      );
      expect(find.byKey(const Key('prepare-spell-cure-wounds')), findsOneWidget);
      expect(find.byKey(const Key('prepare-spell-bless')), findsOneWidget);
      expect(find.byKey(const Key('prepare-spell-spiritual-weapon')), findsOneWidget);

      await tester.enterText(find.byKey(const Key('prepare-search-cleric')), 'bles');
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('prepare-spell-bless')), findsOneWidget);
      expect(find.byKey(const Key('prepare-spell-cure-wounds')), findsNothing);

      await tester.enterText(find.byKey(const Key('prepare-search-cleric')), '');
      await tester.pumpAndSettle();
      await tapPrepareKey(tester, 'prepare-level-cleric-2');
      expect(find.byKey(const Key('prepare-spell-spiritual-weapon')), findsOneWidget);
      expect(find.byKey(const Key('prepare-spell-bless')), findsNothing);

      await tapPrepareKey(tester, 'prepare-level-cleric-2');
      await tapPrepareKey(tester, 'prepare-category-cleric-Healing');
      expect(find.byKey(const Key('prepare-spell-cure-wounds')), findsOneWidget);
      expect(find.byKey(const Key('prepare-spell-bless')), findsNothing);
    });

    testWidgets('the always prepared ones are fixed on top and do not count', (tester) async {
      await pumpPrepare(
        tester,
        preparation: makePreparationJson(
          alwaysPrepared: [makePreparationSpellJson('bless', 'Bless', category: 'Buff')],
        ),
      );
      expect(find.text('Always prepared'), findsOneWidget);
      expect(find.byKey(const Key('prepare-always-bless')), findsOneWidget);
      expect(find.text('0 of 2'), findsOneWidget);
    });

    testWidgets('server errors show inline', (tester) async {
      final (:characters, hub: _, router: _) = await pumpPrepare(tester);
      characters.prepareError = dioError(400);
      await tapPrepareKey(tester, 'prepare-spell-cure-wounds');
      await tapPrepareKey(tester, 'prepare-confirm');

      expect(find.byKey(const Key('prepare-error')), findsOneWidget);
      expect(find.byKey(const Key('prepare-spells')), findsOneWidget);
    });

    testWidgets('every spell carries the icon of its category', (tester) async {
      await pumpPrepare(tester);
      for (final category in ['Healing', 'Buff', 'Damage', 'Defense']) {
        expect(find.byKey(Key('spell-category-$category')), findsWidgets);
      }
    });
  });
}
