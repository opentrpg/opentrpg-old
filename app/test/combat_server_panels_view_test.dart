import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_renderer_fixtures.dart' show barbarianJson;
import 'class_panel_row_json.dart' show panelJson, rowJson;
import 'combat_fixtures.dart';
import 'helpers/character_fakes.dart';
import 'combat_server_panels_fixtures.dart';

void main() {
  group('server panels in the combat view', () {
    testWidgets('a class with a server panel draws PanelView, the other draws nothing', (
      tester,
    ) async {
      await pumpCombat(tester, characters: barbarianRepo());
      expect(find.byKey(const Key('rage-use')), findsOneWidget);
      expect(find.byKey(const Key('rage-damage-row')), findsOneWidget);
      expect(find.byKey(const Key('class-panel-barbarian')), findsOneWidget);
      expect(find.byKey(const Key('class-panel-rogue')), findsNothing);
    });

    testWidgets('a pack feature row is titled with the feature name, never its index', (
      tester,
    ) async {
      final repo = RunPanelsRepository(
        characters: [
          {
            ...makeCharacterJson(
              status: 'Active',
              ownerUserId: 'u1',
              classes: const [
                {'classIndex': 'example-tinkerer', 'className': 'Tinkerer', 'level': 3},
              ],
              combat: combatWithPanels([
                panelJson('example-tinkerer', 3, [
                  rowJson('gadget', 'action', {
                    'feature': 'example-tinkerer-gadget-belt',
                    'label': 'Deploy',
                  }),
                  rowJson('terrain', 'action', {
                    'feature': 'example-tinkerer-1-terrain',
                    'label': 'Scout',
                  }),
                ]),
              ]),
            ),
            'features': [
              {
                'index': 'example-tinkerer-gadget-belt',
                'name': 'Gadget Belt',
                'classIndex': 'example-tinkerer',
                'className': 'Tinkerer',
                'level': 1,
                'language': 'en',
              },
            ],
            'choices': [
              {
                'level': 1,
                'classIndex': 'example-tinkerer',
                'key': 'example-tinkerer-1-terrain',
                'name': 'Favored Terrain',
              },
            ],
          },
        ],
      );
      await pumpCombat(tester, characters: repo);
      expect(find.text('Gadget Belt'), findsOneWidget);
      expect(find.text('Favored Terrain'), findsOneWidget);
      expect(find.textContaining('example-tinkerer-'), findsNothing);
    });

    testWidgets('without combat.panels no panel is drawn', (tester) async {
      final repo = repoCombat(classes: barbarianRogueClasses);
      await pumpCombat(tester, characters: repo);
      expect(find.byKey(const Key('rage-row')), findsNothing);
      expect(find.byKey(const Key('class-panel-rogue')), findsNothing);
    });

    testWidgets('a malformed panel shows an error state and no fallback', (tester) async {
      final repo = repoCombat(
        classes: barbarianRogueClasses,
        combat: combatWithPanels([
          {'classIndex': 'barbarian', 'level': 5},
        ]),
      );
      await pumpCombat(tester, characters: repo);
      expect(find.byKey(const Key('class-panel-error-barbarian')), findsOneWidget);
      expect(find.textContaining('rows'), findsWidgets);
      expect(find.byKey(const Key('class-panel-rogue')), findsNothing);
    });

    testWidgets('a row without its uses is left out and the rest of the panel draws', (
      tester,
    ) async {
      final panel = barbarianJson();
      (panel['rows']! as List).add({
        'id': 'example-hex',
        'kind': 'counter',
        'feature': 'example-hex',
        'resource': 'example-hex',
        'uses': null,
      });
      final repo = repoCombat(classes: barbarianRogueClasses, combat: combatWithPanels([panel]));
      await pumpCombat(tester, characters: repo);
      expect(find.byKey(const Key('class-panel-error-barbarian')), findsNothing);
      expect(find.byKey(const Key('rage-use')), findsOneWidget);
      expect(find.byKey(const Key('example-hex-row')), findsNothing);
    });

    testWidgets('running a row posts the row, then the sheet reloads', (tester) async {
      final repo = barbarianRepo();
      await pumpCombat(tester, characters: repo);
      expect(find.byKey(const Key('rage-active')), findsNothing);
      await tapCombat(tester, 'rage-use');
      final run = repo.runs.single;
      expect(run.classIndex, 'barbarian');
      expect(run.row, 'rage');
      expect(run.params, isEmpty);
      expect(find.byKey(const Key('rage-active')), findsOneWidget);
      await tapCombat(tester, 'rage-end');
      expect(repo.runs.last.params, {'end': true});
    });

    testWidgets('a run error is shown and nothing else changes', (tester) async {
      final repo = barbarianRepo();
      await pumpCombat(tester, characters: repo);
      repo.error = Exception('boom');
      await tapCombat(tester, 'rage-use');
      expect(repo.runs, isEmpty);
      expect(find.byKey(const Key('rage-active')), findsNothing);
    });

    testWidgets('a heal with dice rolls the value and sends it as params.value', (tester) async {
      final repo = fighterRepo();
      await pumpCombat(tester, characters: repo, face: 4);
      await tapCombat(tester, 'second-wind-use');
      expect(repo.runs.single.row, 'second-wind');
      expect(repo.runs.single.params, {'value': 9});
    });

    testWidgets('the pool target other asks for a character and sends its id', (tester) async {
      final repo = paladinRepo();
      await pumpCombat(tester, characters: repo);
      await tapCombat(tester, 'loh-use-self');
      expect(repo.runs.last.params, {'amount': 1, 'target': 'self'});
      await tapCombat(tester, 'loh-use-other');
      expect(find.byKey(const Key('loh-other-sheet')), findsOneWidget);
      expect(find.byKey(const Key('loh-target-free')), findsNothing);
      await tapCombat(tester, 'loh-target-ch2');
      expect(repo.runs.last.classIndex, 'paladin');
      expect(repo.runs.last.row, 'loh');
      expect(repo.runs.last.params, {'amount': 1, 'target': 'other', 'targetCharacterId': 'ch2'});
    });
  });
}
