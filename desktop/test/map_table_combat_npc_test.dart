import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' show RaceSummary;

import '../../app/test/helpers/app_pump.dart';
import '../../app/test/helpers/catalog_fakes.dart';
import '../../app/test/helpers/character_fakes.dart';
import '../../app/test/helpers/encounter_fakes.dart';
import 'map_table_combat_fixtures.dart';

void main() {
  testWidgets(
    'Quick NPC makes up a name and race, both can be changed by hand and Save creates the NPC',
    (tester) async {
      final characters = FakeCharactersRepository(isDm: true);
      final fakes = AppFakes(
        characters: characters,
        catalog: FakeCatalogRepository(
          raceList: const [
            RaceSummary(index: 'dwarf', name: 'Dwarf'),
            RaceSummary(index: 'elf', name: 'Elf'),
            RaceSummary(index: 'tiefling', name: 'Tiefling'),
          ],
        ),
      );
      await pumpCombatTable(tester, encounter: fightRepository(), fakes: fakes);

      expect(find.byTooltip('Quick NPC · G'), findsOneWidget);
      await tester.tap(find.byKey(const Key('tool-rail-npc')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('floating-npc')), findsOneWidget);

      final field = find.byKey(const Key('npc-generator-name'));
      String name() => tester.widget<TextField>(field).controller!.text;
      expect(name(), isNotEmpty);
      await tester.tap(find.byKey(const Key('npc-generator-again')));
      await tester.pump();
      expect(name(), isNotEmpty);

      await tester.enterText(field, 'Brunhilde Rocaviva');
      await tester.tap(find.byKey(const Key('npc-generator-race')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Tiefling').last);
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('npc-generator-save')));
      await tester.pumpAndSettle();
      expect(characters.created.single.name, 'Brunhilde Rocaviva');
      expect(characters.created.single.owner, (userId: null));
      expect(characters.patches.single.raceIndex, 'tiefling');
      expect(characters.activated, ['new1']);
      expect(find.text('Saved: Brunhilde Rocaviva'), findsOneWidget);
      expect(name(), isNot('Brunhilde Rocaviva'));

      await tester.tap(find.byKey(const Key('npc-generator-lock')));
      await tester.pump();
      final race = tester
          .widget<DropdownButtonFormField<String>>(find.byKey(const Key('npc-generator-race')))
          .initialValue;
      for (var i = 0; i < 5; i++) {
        await tester.tap(find.byKey(const Key('npc-generator-again')));
        await tester.pump();
        expect(
          tester
              .widget<DropdownButtonFormField<String>>(find.byKey(const Key('npc-generator-race')))
              .initialValue,
          race,
        );
      }
    },
  );

  testWidgets('with a combat going on, Save and add to the combat creates the NPC and adds it', (
    tester,
  ) async {
    final characters = FakeCharactersRepository(isDm: true);
    final fight = fightRepository();
    final fakes = AppFakes(
      characters: characters,
      catalog: FakeCatalogRepository(
        raceList: const [RaceSummary(index: 'half-elf', name: 'Half-Elf')],
      ),
    );
    await pumpCombatTable(tester, encounter: fight, fakes: fakes);
    await tester.tap(find.byKey(const Key('tool-rail-npc')));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('npc-generator-name')), 'Neriane Lindesol');
    await tester.pump();

    await tester.tap(find.byKey(const Key('npc-generator-save-join')));
    await tester.pumpAndSettle();

    expect(characters.activated, ['new1']);
    expect(fight.added, ['new1']);
    expect(find.text('Saved and added to the combat: Neriane Lindesol'), findsOneWidget);
  });

  testWidgets('without a combat there is no Save and add to the combat; a save error is shown', (
    tester,
  ) async {
    final characters = FakeCharactersRepository(isDm: true);
    final fakes = AppFakes(
      characters: characters,
      catalog: FakeCatalogRepository(
        raceList: const [RaceSummary(index: 'elf', name: 'Elf')],
      ),
    );
    await pumpCombatTable(tester, encounter: FakeEncounterRepository(), fakes: fakes);
    await tester.tap(find.byKey(const Key('tool-rail-npc')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('npc-generator-save-join')), findsNothing);

    characters.error = Exception('offline');
    await tester.tap(find.byKey(const Key('npc-generator-save')));
    await tester.pumpAndSettle();
    expect(find.byType(SnackBar), findsOneWidget);
    expect(characters.activated, isEmpty);
  });

  testWidgets('without NPC name tables the generator is not offered', (tester) async {
    final fakes = AppFakes(
      characters: FakeCharactersRepository(isDm: true),
      catalog: FakeCatalogRepository(
        raceList: const [RaceSummary(index: 'elf', name: 'Elf')],
        npcNameTables: const [],
      ),
    );
    await pumpCombatTable(tester, encounter: FakeEncounterRepository(), fakes: fakes);
    expect(find.byKey(const Key('tool-rail-npc')), findsNothing);
    expect(find.byKey(const Key('tool-rail-characters')), findsOneWidget);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyG);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('floating-npc')), findsNothing);
  });
}
