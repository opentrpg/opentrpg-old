import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';

import 'helpers/app_pump.dart';
import 'helpers/combat_tabs.dart';

import 'pending_sequence_fixtures.dart';

void main() {
  group('rest rolls', () {
    testWidgets('one field per die, validates 1..die and saves the values', (tester) async {
      final (:characters, hub: _, :router) = await sequencePump(
        tester,
        sequenceCharacter(rollsPending: true),
      );
      expect(locationOf(router), sequencePlayerRoute);
      await sequenceOpen(tester, 'rest-rolls');
      expect(locationOf(router), sequenceRollsRoute);
      expect(find.byKey(const Key('rest-rolls')), findsOneWidget);
      expect(find.text('Roll 2 d20.'), findsOneWidget);
      expect(find.byKey(const Key('wizard-close')), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(locationOf(router), sequencePlayerRoute);
      await sequenceOpen(tester, 'rest-rolls');

      FilledButton save() => tester.widget<FilledButton>(find.byKey(const Key('rest-rolls-save')));
      expect(save().onPressed, isNull);

      await tester.enterText(find.byKey(const Key('rest-roll-r-portent-0')), '14');
      await tester.enterText(find.byKey(const Key('rest-roll-r-portent-1')), '21');
      await tester.pumpAndSettle();
      expect(find.text('Enter a number from 1 to 20'), findsOneWidget);
      expect(save().onPressed, isNull);

      await tester.enterText(find.byKey(const Key('rest-roll-r-portent-1')), '3');
      await tester.pumpAndSettle();
      expect(save().onPressed, isNotNull);
      await sequenceTapKey(tester, 'rest-rolls-save');

      expect(characters.rollSaves.single.resourceId, 'r-portent');
      expect(characters.rollSaves.single.values, [14, 3]);
      expect(locationOf(router), sequencePlayerRoute);
      await openCombatSection(tester, 'resources');
      expect(find.byKey(const Key('resource-r-portent-rolls')), findsOneWidget);
      expect(find.text('Rolls: 14 · 3'), findsOneWidget);
    });

    testWidgets('"Roll" fills each roll with the virtual die', (tester) async {
      final (:characters, hub: _, router: _) = await sequencePump(
        tester,
        sequenceCharacter(rollsPending: true),
      );
      await sequenceOpen(tester, 'rest-rolls');
      await sequenceTapKey(tester, 'rest-roll-r-portent-0-dice');
      await sequenceTapKey(tester, 'rest-roll-r-portent-1-dice');
      final values = [
        for (var i = 0; i < 2; i++)
          int.parse(
            tester.widget<TextField>(find.byKey(Key('rest-roll-r-portent-$i'))).controller!.text,
          ),
      ];
      expect(values, everyElement(inInclusiveRange(1, 20)));
      await sequenceTapKey(tester, 'rest-rolls-save');
      expect(characters.rollSaves.single.values, values);
    });

    testWidgets(
      'without pending rolls there is nothing to do and the resource shows the saved ones',
      (tester) async {
        final (characters: _, hub: _, :router) = await sequencePump(
          tester,
          sequenceCharacter(
            resources: [
              sequencePortent(pending: false, rolls: [7, 18]),
            ],
          ),
        );
        expect(locationOf(router), sequencePlayerRoute);
        expect(find.byKey(const Key('todo-tray')), findsNothing);
        await openCombatSection(tester, 'resources');
        expect(find.text('Rolls: 7 · 18'), findsOneWidget);
      },
    );
  });

  group('pending steps in To do', () {
    testWidgets('each one waits in To do and opens only when the player asks', (tester) async {
      final (characters: _, :hub, :router) = await sequencePump(
        tester,
        sequenceCharacter(invalid: [sequenceInvalidStyle()], preparation: true, rollsPending: true),
        plan: sequenceStylePlan(),
      );
      expect(locationOf(router), sequencePlayerRoute);
      expect(find.byKey(const Key('todo-invalid-choices:ch1')), findsOneWidget);
      expect(find.byKey(const Key('todo-prepare-spells:ch1')), findsOneWidget);
      expect(find.byKey(const Key('todo-rest-rolls:ch1')), findsOneWidget);

      await sequenceOpen(tester, 'invalid-choices');
      await sequenceTapKey(tester, 'replace-option-replace.dueling-defense');
      await sequenceTapKey(tester, 'invalid-choices-confirm');
      expect(locationOf(router), sequencePlayerRoute);
      expect(find.byKey(const Key('todo-invalid-choices:ch1')), findsNothing);

      await sequenceOpen(tester, 'prepare-spells');
      await sequenceTapKey(tester, 'prepare-spell-cure-wounds');
      await sequenceTapKey(tester, 'prepare-confirm');
      expect(locationOf(router), sequencePlayerRoute);

      await sequenceOpen(tester, 'rest-rolls');
      await tester.enterText(find.byKey(const Key('rest-roll-r-portent-0')), '5');
      await tester.enterText(find.byKey(const Key('rest-roll-r-portent-1')), '6');
      await tester.pumpAndSettle();
      await sequenceTapKey(tester, 'rest-rolls-save');
      expect(locationOf(router), sequencePlayerRoute);
      hub.emit(const CharacterUpdated(campaignId: 'c1', characterId: 'ch1'));
      await tester.pumpAndSettle();
      expect(locationOf(router), sequencePlayerRoute);
      expect(find.byKey(const Key('todo-tray')), findsNothing);
    });

    testWidgets('a granted level waits next to everything else', (tester) async {
      final (characters: _, hub: _, :router) = await sequencePump(
        tester,
        sequenceCharacter(
          invalid: [sequenceInvalidFeat()],
          preparation: true,
          rollsPending: true,
          pendingLevelUpTo: 5,
        ),
      );
      expect(locationOf(router), sequencePlayerRoute);
      expect(find.byKey(const Key('todo-level-up:ch1:5')), findsOneWidget);
      expect(find.text('Level up to 5'), findsOneWidget);
    });
  });
}
