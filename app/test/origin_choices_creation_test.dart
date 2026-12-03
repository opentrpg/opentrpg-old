import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';
import 'origin_choices_fixtures.dart';

void main() {
  group('race and background choices in creation', () {
    testWidgets(
      'appears after the background, creates the draft and asks the server for the plan',
      (tester) async {
        final characters = await originToBackground(tester);
        expect(characters.created, isEmpty);
        await originNext(tester);

        expect(find.byKey(const Key('step-origin')), findsOneWidget);
        expect(find.text('Step 7 of 10 · Elecciones de raza y trasfondo'), findsOneWidget);
        expect(characters.created.single.name, 'Merlina');
        final early = characters.patches.single;
        expect(early.raceIndex, 'half-elf');
        expect(early.classes!.single.classIndex, 'fighter');
        expect(
          early.proficiencies!.where((p) => p.type == ProficiencyType.skill).map((p) => p.key),
          containsAll(['athletics', 'survival']),
        );

        expect(find.text('Mejora de característica (raza)'), findsOneWidget);
        expect(find.text('+1 a 2 características distintas.'), findsOneWidget);
        expect(find.byKey(const Key('origin-option-race.abilityBonuses-str')), findsOneWidget);
        expect(find.byKey(const Key('origin-count-race.skills')), findsOneWidget);
      },
    );

    testWidgets('it does not advance without the required ones and they are saved with the PUT', (
      tester,
    ) async {
      final characters = await originToBackground(tester);
      await originNext(tester);

      await originNext(tester);
      expect(find.byKey(const Key('step-origin')), findsOneWidget);
      expect(
        find.text('Mejora de característica (raza): faltan 2 elecciones'),
        findsOneWidget,
        reason: 'the first pending error is shown under the step',
      );
      expect(characters.originSaves, isEmpty);

      await originTap(tester, find.byKey(const Key('origin-option-race.abilityBonuses-str')));
      await originTap(tester, find.byKey(const Key('origin-option-race.abilityBonuses-wis')));
      await originTap(tester, find.byKey(const Key('origin-option-race.abilityBonuses-dex')));
      expect(find.text('2 of 2'), findsOneWidget);
      await originNext(tester);
      expect(find.text('Habilidades (raza): falta 1 elección'), findsOneWidget);

      await originTap(tester, find.byKey(const Key('origin-option-race.skills-perception')));
      await originNext(tester);

      expect(characters.originSaves.single, [
        {
          'key': 'race.abilityBonuses',
          'selected': ['str', 'wis'],
        },
        {
          'key': 'race.skills',
          'selected': ['perception'],
        },
      ]);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
    });

    testWidgets('optional languages are not asked here (they have their own step)', (tester) async {
      await originToBackground(tester);
      await originNext(tester);
      expect(find.byKey(const Key('origin-choice-race.languages')), findsNothing);
      expect(find.text('Idiomas (raza)'), findsNothing);
    });

    testWidgets('an optional choice is shown and does not block', (tester) async {
      await originToBackground(
        tester,
        choices: [
          makeOriginChoiceJson(
            key: 'background.tools',
            name: 'Herramientas (trasfondo)',
            kind: 'Tool',
            source: 'background',
            choose: 1,
            required: 0,
            freeText: true,
            options: const [],
          ),
        ],
      );
      await originNext(tester);

      expect(find.text('Herramientas (trasfondo)'), findsOneWidget);
      expect(find.text('Background · optional'), findsOneWidget);
      await originNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
    });

    testWidgets('a feat asks for the ability it raises when there are several', (tester) async {
      final characters = await originToBackground(
        tester,
        choices: [
          makeOriginChoiceJson(
            key: 'race.feat',
            name: 'Dote (raza)',
            kind: 'Feat',
            options: [
              {
                'index': 'grappler',
                'name': 'Grappler',
                'eligible': true,
                'description': <String>[],
                'abilityIncrease': {
                  'amount': 1,
                  'from': ['str', 'dex'],
                },
              },
              {
                'index': 'tavern-brawler',
                'name': 'Tavern Brawler',
                'eligible': false,
                'reason': 'Requiere Fuerza 13.',
                'description': <String>[],
              },
            ],
          ),
        ],
      );
      await originNext(tester);

      expect(find.text('Requiere Fuerza 13.'), findsOneWidget);
      await originTap(tester, find.byKey(const Key('origin-option-race.feat-tavern-brawler')));
      expect(find.text('0 of 1'), findsOneWidget);

      await originTap(tester, find.byKey(const Key('origin-option-race.feat-grappler')));
      await originNext(tester);
      expect(find.text('Dote (raza): elige la característica que sube Grappler'), findsOneWidget);

      await originTap(tester, find.byKey(const Key('origin-feat-ability-dex')));
      await originNext(tester);
      expect(characters.originSaves.single.single, {
        'key': 'race.feat',
        'selected': {'feat': 'grappler', 'ability': 'dex'},
      });
    });
  });
}
