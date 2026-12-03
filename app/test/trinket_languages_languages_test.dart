import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'trinket_languages_fixtures.dart';

void main() {
  group('languages', () {
    testWidgets('human: the fixed ones are locked and the second extra one stays blocked', (
      tester,
    ) async {
      await trinketToBackground(tester, race: 'human');

      expect(languagesCounter(tester), 'Languages to choose 0/1');
      expect(languageState(tester, 'Common'), SelectionState.locked);
      expect(
        find.descendant(
          of: find.byKey(const Key('lang-Common')),
          matching: find.text('From the race'),
        ),
        findsOneWidget,
      );
      expect(find.text('You have 1 language left to choose'), findsOneWidget);

      await trinketTap(tester, find.byKey(const Key('lang-Dwarvish')));
      expect(languagesCounter(tester), 'Languages to choose 1/1');
      expect(languageState(tester, 'Dwarvish'), SelectionState.selected);
      expect(languageState(tester, 'Elvish'), SelectionState.blocked);
      expect(find.byKey(const Key('wizard-languages-remaining')), findsNothing);

      await trinketTap(tester, find.byKey(const Key('lang-Elvish')));
      await trinketTap(tester, find.byKey(const Key('lang-Common')));
      expect(languageState(tester, 'Elvish'), SelectionState.blocked);
      expect(languageState(tester, 'Common'), SelectionState.locked);
      expect(languagesCounter(tester), 'Languages to choose 1/1');
    });

    testWidgets(
      'high elf acolyte: 1 + 2 extra, distributed in the PUT and the fixed ones on the sheet',
      (tester) async {
        final setup = await trinketToBackground(
          tester,
          race: 'elf',
          subrace: 'high-elf',
          background: 'Acolyte',
        );
        expect(languagesCounter(tester), 'Languages to choose 0/3');
        expect(languageState(tester, 'Elvish'), SelectionState.locked);

        for (final l in ['Dwarvish', 'Giant', 'Orc']) {
          await trinketTap(tester, find.byKey(Key('lang-$l')));
        }
        expect(languagesCounter(tester), 'Languages to choose 3/3');
        expect(languageState(tester, 'Goblin'), SelectionState.blocked);

        await trinketSubmit(tester);

        final patch = setup.characters.patches.single;
        expect(
          {
            for (final p in patch.proficiencies!)
              if (p.type == ProficiencyType.language) p.key,
          },
          {'Common', 'Elvish'},
        );
        final saved = {for (final a in setup.characters.originSaves.last) a['key']: a['selected']};
        expect(saved['race.subrace.languages.extra-language'], ['Dwarvish']);
        expect(saved['background.languages.base'], ['Giant', 'Orc']);
      },
    );

    testWidgets('fewer than offered warns but lets advance', (tester) async {
      await trinketToBackground(tester, race: 'elf', subrace: 'high-elf', background: 'Acolyte');
      await trinketTap(tester, find.byKey(const Key('lang-Giant')));
      expect(find.text('You have 2 languages left to choose'), findsOneWidget);

      await trinketNext(tester);
      expect(find.byKey(const Key('step-equipment')), findsOneWidget);
    });

    testWidgets('changing background trims the surplus selection', (tester) async {
      await trinketToBackground(tester, race: 'elf', subrace: 'high-elf', background: 'Acolyte');
      for (final l in ['Dwarvish', 'Giant', 'Orc']) {
        await trinketTap(tester, find.byKey(Key('lang-$l')));
      }

      await trinketBackground(tester, 'No background');
      expect(languagesCounter(tester), 'Languages to choose 1/1');
      expect(languageState(tester, 'Dwarvish'), SelectionState.selected);
      expect(languageState(tester, 'Giant'), SelectionState.blocked);
      expect(languageState(tester, 'Orc'), SelectionState.blocked);
    });

    testWidgets('an option with a restricted list admits only those languages', (tester) async {
      await trinketToBackground(tester, race: 'dwarf', background: 'Guardia de ejemplo');
      expect(languagesCounter(tester), 'Languages to choose 0/1');
      expect(languageState(tester, 'Dwarvish'), SelectionState.locked);
      expect(languageState(tester, 'Elvish'), SelectionState.blocked);
      expect(languageState(tester, 'Orc'), SelectionState.available);

      await trinketTap(tester, find.byKey(const Key('lang-Elvish')));
      await trinketTap(tester, find.byKey(const Key('lang-Orc')));
      expect(languageState(tester, 'Orc'), SelectionState.selected);
    });

    testWidgets('without choices it explains it', (tester) async {
      await trinketToBackground(tester, race: 'dwarf');
      expect(languagesCounter(tester), 'Your race and background give you no additional languages');
      expect(languageState(tester, 'Elvish'), SelectionState.blocked);
    });
  });
}
