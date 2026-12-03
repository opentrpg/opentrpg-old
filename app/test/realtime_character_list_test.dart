import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import 'helpers/character_fakes.dart';
import 'realtime_fixtures.dart';

List<Map<String, dynamic>> _party() => [
  makeCharacterJson(status: 'Active', combat: makeCombatJson()),
  makeCharacterJson(id: 'ch2', ownerUserId: 'u2', name: 'Brisa', status: 'Active'),
];

List<CharacterSummary> _listed(WidgetTester tester) => ProviderScope.containerOf(
  tester.element(find.byType(Scaffold).first),
).read(campaignCharactersControllerProvider('c1')).requireValue;

void main() {
  group('character list on events', () {
    testWidgets('character.updated refetches only that entry and replaces it', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: _party(),
      );
      final lists = characters.listReads;
      characters.characterJsons['ch2']!['hitPointsCurrent'] = 4;

      hub.emit(characterUpdated(characterId: 'ch2'));
      await tester.pumpAndSettle();

      expect(characters.listReads, lists);
      expect(characters.summaryReads, ['ch2']);
      final listed = _listed(tester);
      expect(listed.map((c) => c.id), ['ch1', 'ch2']);
      expect(listed[1].raw['hitPointsCurrent'], 4);
    });

    testWidgets('events of the same character in one frame share one entry request', (
      tester,
    ) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: _party(),
      );
      final lists = characters.listReads;

      hub.emit(characterUpdated(characterId: 'ch2'));
      hub.emit(characterUpdated(characterId: 'ch2'));
      await tester.pumpAndSettle();

      expect(characters.listReads, lists);
      expect(characters.summaryReads, ['ch2']);
    });

    testWidgets('several characters in one frame reload the whole list once', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: _party(),
      );
      final lists = characters.listReads;

      hub.emit(characterUpdated());
      hub.emit(characterUpdated(characterId: 'ch2'));
      await tester.pumpAndSettle();

      expect(characters.listReads, lists + 1);
      expect(characters.summaryReads, isEmpty);
    });

    testWidgets('an unknown character or a renamed one reloads the whole list', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: _party(),
      );
      final lists = characters.listReads;
      characters.characterJsons['ch3'] = makeCharacterJson(id: 'ch3', name: 'Corvo');

      hub.emit(characterUpdated(characterId: 'ch3'));
      await tester.pumpAndSettle();
      expect(characters.listReads, lists + 1);

      characters.characterJsons['ch2']!['name'] = 'Aurora';
      hub.emit(characterUpdated(characterId: 'ch2'));
      await tester.pumpAndSettle();

      expect(characters.summaryReads, ['ch2']);
      expect(characters.listReads, lists + 2);
      expect(_listed(tester).map((c) => c.name), ['Thorin', 'Aurora', 'Corvo']);
    });

    testWidgets('a failed entry request reloads the whole list', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: _party(),
      );
      final lists = characters.listReads;
      characters.characterJsons.remove('ch2');

      hub.emit(characterUpdated(characterId: 'ch2'));
      await tester.pumpAndSettle();

      expect(characters.listReads, lists + 1);
      expect(_listed(tester).map((c) => c.id), ['ch1']);
    });

    testWidgets('sync.gap reloads the whole list', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(tester);
      final lists = characters.listReads;

      hub.emit(const SyncGap(campaignId: 'c1'));
      await tester.pumpAndSettle();

      expect(characters.listReads, lists + 1);
      expect(characters.summaryReads, isEmpty);
    });
  });
}
