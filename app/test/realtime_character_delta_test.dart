import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import 'helpers/character_fakes.dart';
import 'realtime_fixtures.dart';

List<Map<String, dynamic>> _party() => [
  {...makeCharacterJson(status: 'Active', combat: makeCombatJson()), 'version': 4},
  {
    ...makeCharacterJson(id: 'ch2', ownerUserId: 'u2', name: 'Brisa', status: 'Active'),
    'version': 7,
  },
];

ProviderContainer _container(WidgetTester tester) =>
    ProviderScope.containerOf(tester.element(find.byType(Scaffold).first));

CharacterSummary _line(WidgetTester tester, String id) =>
    _container(tester)
        .read(campaignCharactersControllerProvider('c1'))
        .requireValue
        .firstWhere((c) => c.id == id);

CharacterDetail _sheet(WidgetTester tester) =>
    _container(tester).read(characterControllerProvider('ch1')).requireValue;

Map<String, Object?> _event(String characterId, Map<String, Object?> delta) => {
  'type': CharacterUpdated.type,
  'campaignId': 'c1',
  'characterId': characterId,
  'delta': delta,
};

void main() {
  group('character deltas', () {
    testWidgets('a delta that follows the held version patches the list and the sheet', (
      tester,
    ) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: _party(),
      );
      final (lists, reads) = (characters.listReads, characters.reads.length);

      hub.emitJson(
        _event('ch1', {
          'version': 5,
          'base': 4,
          'updatedAt': '2026-12-04T10:00:00Z',
          'hitPointsCurrent': 9,
        }),
      );
      await tester.pumpAndSettle();

      expect((characters.listReads, characters.reads.length), (lists, reads));
      expect(characters.summaryReads, isEmpty);
      expect(_line(tester, 'ch1').raw['hitPointsCurrent'], 9);
      expect(_sheet(tester).raw['hitPointsCurrent'], 9);
      expect(_sheet(tester).raw['version'], 5);
    });

    testWidgets('a version gap refetches the line and the sheet', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: _party(),
      );
      final reads = characters.reads.length;
      characters.characterJsons['ch1']!['hitPointsCurrent'] = 11;

      hub.emitJson(
        _event('ch1', {
          'version': 7,
          'base': 6,
          'updatedAt': '2026-12-04T10:00:00Z',
          'hitPointsCurrent': 9,
        }),
      );
      await tester.pumpAndSettle();

      expect(characters.summaryReads, ['ch1']);
      expect(characters.reads.length, greaterThan(reads));
      expect(_sheet(tester).raw['hitPointsCurrent'], 11);
    });

    testWidgets('a delta with an unknown field is handled as an id-only event', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: _party(),
      );

      hub.emitJson(_event('ch1', {'version': 5, 'base': 4, 'conditions': []}));
      await tester.pumpAndSettle();

      expect(characters.summaryReads, ['ch1']);
    });

    testWidgets('another character\'s shared delta moves its line version without requests', (
      tester,
    ) async {
      final party = _party()..[1]['hitPointsCurrent'] = null;
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: party,
      );
      final (lists, reads) = (characters.listReads, characters.reads.length);

      hub.emitJson(_event('ch2', {'version': 8, 'base': 7}));
      await tester.pumpAndSettle();

      expect((characters.listReads, characters.reads.length), (lists, reads));
      expect(characters.summaryReads, isEmpty);
      expect(_line(tester, 'ch2').raw['version'], 8);
    });

    testWidgets('a shared delta does not patch a line that shows hit points', (tester) async {
      final (:hub, :characters, stash: _, router: _) = await pumpRealtimeShell(
        tester,
        party: _party(),
      );

      hub.emitJson(_event('ch1', {'version': 5, 'base': 4}));
      await tester.pumpAndSettle();

      expect(characters.summaryReads, ['ch1']);
    });
  });
}
