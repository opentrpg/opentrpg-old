import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/panel/panel_rows.dart';

import 'class_panel_renderer_fixtures.dart' show barbarianJson, paladinJson;

void main() {
  group('combat.panels model', () {
    test('absent panels give an empty list and no errors', () {
      final combat = CombatSummary.fromJson({'attacks': <Object?>[]});
      expect(combat.panels, isEmpty);
      expect(combat.panelErrors, isEmpty);
      expect(combat.serverPanelOf('barbarian'), isNull);
    });

    test('panels are parsed in order and found by class', () {
      final combat = CombatSummary.fromJson({
        'panels': [barbarianJson(), paladinJson()],
      });
      expect(combat.panels.map((p) => p.classIndex), ['barbarian', 'paladin']);
      expect(combat.serverPanelOf('paladin')!.subclassIndex, 'devotion');
      expect(combat.serverPanelOf('barbarian')!.rows.first, isA<ActionRow>());
      expect(combat.panelErrors, isEmpty);
    });

    test('a malformed panel becomes an error for its class and the others survive', () {
      final broken = {
        'classIndex': 'barbarian',
        'level': 5,
        'rows': [
          {'id': 'x', 'kind': 'teleport'},
        ],
      };
      final combat = CombatSummary.fromJson({
        'panels': [broken, paladinJson()],
      });
      expect(combat.panels.map((p) => p.classIndex), ['paladin']);
      expect(combat.serverPanelOf('barbarian'), isNull);
      final error = combat.panelErrorOf('barbarian')!;
      expect(error.message, contains('unknown row kind "teleport"'));
    });

    test('a panel without a class and a non-list value are reported', () {
      final noClass = CombatSummary.fromJson({
        'panels': [
          {'level': 1, 'rows': <Object?>[]},
        ],
      });
      expect(noClass.panelErrorOf(''), isNotNull);
      final notList = CombatSummary.fromJson({'panels': 'nope'});
      expect(notList.panelErrorOf('')!.message, contains('must be a list'));
    });
  });
}
