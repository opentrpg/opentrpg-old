import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/level_up/character_choices_section.dart';

import 'helpers/character_fakes.dart';
import 'first_class_choices_fixtures.dart';

void main() {
  group('creation wizard', () {
    testWidgets('a human fighter chooses a style in the "Your class" step', (tester) async {
      final characters = await firstClassToBackground(tester, choices: firstClassChoicesJson());
      await firstClassNext(tester);

      expect(find.byKey(const Key('step-origin')), findsOneWidget);
      expect(find.text('Step 7 of 10 · Class choices'), findsOneWidget);
      expect(find.text('Your class'), findsOneWidget);
      expect(find.text('Fighting Style'), findsOneWidget);
      expect(find.text('Class · level 1'), findsWidgets);
      expect(find.byKey(const Key('origin-choice-class.estilo-arma-weapon')), findsNothing);

      await firstClassNext(tester);
      expect(find.text('Fighting Style: 1 choice missing'), findsOneWidget);

      await firstClassTap(
        tester,
        find.byKey(const Key('origin-option-class.fighting-style-estilo-arma')),
      );
      expect(find.byKey(const Key('origin-choice-class.estilo-arma-weapon')), findsOneWidget);
      await firstClassNext(tester);
      expect(find.text('Arma del estilo: 1 choice missing'), findsOneWidget);
      await firstClassTap(
        tester,
        find.byKey(const Key('origin-option-class.estilo-arma-weapon-longsword')),
      );
      await tester.enterText(find.byKey(const Key('origin-text-class.gaming-set-0')), 'Dados');
      await tester.pumpAndSettle();
      expect(find.text('Valor 1'), findsNothing, reason: 'a tool is labelled as such');
      await firstClassNext(tester);

      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
      expect(characters.originSaves.single, [
        {
          'key': 'class.fighting-style',
          'selected': ['estilo-arma'],
        },
        {
          'key': 'class.estilo-arma-weapon',
          'selected': ['longsword'],
        },
        {
          'key': 'class.gaming-set',
          'selected': ['Dados'],
        },
      ]);
    });

    testWidgets('with race and class the step is titled "Your origin and your class"', (
      tester,
    ) async {
      await firstClassToBackground(
        tester,
        race: 'half-elf',
        choices: [makeOriginChoiceJson(), ...firstClassChoicesJson().take(1)],
      );
      await firstClassNext(tester);
      expect(find.text('Step 7 of 10 · Origin and class choices'), findsOneWidget);
      expect(find.text('Your origin and your class'), findsOneWidget);
      expect(find.text('Habilidades (raza)'), findsOneWidget);
      expect(find.text('Fighting Style'), findsOneWidget);
    });

    testWidgets('a class without level 1 choices does not add the step', (tester) async {
      final characters = await firstClassToBackground(tester, choices: const [], classAsks: false);
      await firstClassNext(tester);
      expect(find.byKey(const Key('step-origin')), findsNothing);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
      expect(characters.created, isEmpty);
    });
  });

  group('sheet', () {
    testWidgets('the class level 1 choices appear with the level 1 ones', (tester) async {
      final json = makeCharacterJson(status: 'Active')
        ..['choices'] = [
          {
            'level': 0,
            'classIndex': '',
            'key': 'race.skills',
            'name': 'Habilidades (raza)',
            'kind': 'Skill',
            'selected': [
              {'index': 'insight', 'name': 'Perspicacia'},
            ],
          },
          {
            'level': 1,
            'classIndex': 'fighter',
            'key': 'fighting-style',
            'name': 'Fighting Style',
            'kind': 'OptionSet',
            'selected': [
              {'index': 'estilo-defensa', 'name': 'Estilo de ejemplo defensivo'},
            ],
          },
        ];
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: CharacterChoicesSection(character: CharacterDetail.fromJson(json))),
        ),
      );
      expect(find.text('Race and background'), findsOneWidget);
      expect(find.text('Level 1'), findsOneWidget);
      expect(find.textContaining('Estilo de ejemplo defensivo'), findsOneWidget);
    });
  });
}
