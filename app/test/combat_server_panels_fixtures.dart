import 'package:opentrpg_dnd5e/characters/models.dart';

import 'class_panel_renderer_fixtures.dart' show barbarianJson, fighterJson, paladinJson;
import 'helpers/character_fakes.dart';

const barbarianRogueClasses = [
  {'classIndex': 'barbarian', 'className': 'Barbarian', 'level': 9},
  {'classIndex': 'rogue', 'className': 'Rogue', 'level': 5},
];

const fighterOnlyClasses = [
  {'classIndex': 'fighter', 'className': 'Fighter', 'level': 5},
];

const paladinOnlyClasses = [
  {'classIndex': 'paladin', 'className': 'Paladin', 'level': 5},
];

Map<String, dynamic> combatWithPanels(List<Object?> panels) => {
  ...makeCombatJson(),
  'panels': panels,
};

class RunCallRecord {
  const RunCallRecord(this.classIndex, this.row, this.params);

  final String classIndex;
  final String row;
  final Map<String, Object?> params;
}

class RunPanelsRepository extends FakeCharactersRepository {
  RunPanelsRepository({super.characters});

  final runs = <RunCallRecord>[];
  List<PanelEffectResult> results = const [];

  @override
  Future<PanelRunResult> runClassAction(
    String id,
    String classIndex,
    String rowId,
    Map<String, Object?> params,
  ) async {
    failIfConfigured();
    runs.add(RunCallRecord(classIndex, rowId, params));
    changeCombat(id, (combat) {
      final panel = (combat['panels'] as List).first as Map;
      final row = (panel['rows'] as List).firstWhere((r) => (r as Map)['id'] == rowId) as Map;
      row['active'] = true;
    });
    return PanelRunResult(character: await get(id), results: results);
  }
}

RunPanelsRepository barbarianRepo() => RunPanelsRepository(
  characters: [
    makeCharacterJson(
      status: 'Active',
      ownerUserId: 'u1',
      classes: barbarianRogueClasses,
      combat: combatWithPanels([barbarianJson()]),
    ),
  ],
);

RunPanelsRepository paladinRepo() => RunPanelsRepository(
  characters: [
    makeCharacterJson(
      status: 'Active',
      ownerUserId: 'u1',
      classes: paladinOnlyClasses,
      combat: combatWithPanels([paladinJson()]),
    ),
    makeCharacterJson(id: 'ch2', name: 'Elara', status: 'Active', ownerUserId: 'u2'),
  ],
);

RunPanelsRepository fighterRepo() => RunPanelsRepository(
  characters: [
    makeCharacterJson(
      status: 'Active',
      ownerUserId: 'u1',
      classes: fighterOnlyClasses,
      combat: combatWithPanels([fighterJson()]),
    ),
  ],
);

RunPanelsRepository panelsRepo(
  List<Map<String, dynamic>> classes,
  List<Object?> panels, {
  List<Map<String, dynamic>>? spellSlots,
  List<Map<String, dynamic>> spellcasting = const [],
  List<Map<String, dynamic>> spells = const [],
  bool ally = false,
  String ownerUserId = 'u1',
}) => RunPanelsRepository(
  characters: [
    makeCharacterJson(
      status: 'Active',
      ownerUserId: ownerUserId,
      classes: classes,
      spellcasting: spellcasting,
      spells: spells,
      combat: {
        ...makeCombatJson(spellSlots: spellSlots),
        'panels': panels,
      },
    ),
    if (ally) makeCharacterJson(id: 'ch2', name: 'Elara', status: 'Active', ownerUserId: 'u2'),
  ],
);

const druidClasses = [
  {'classIndex': 'druid', 'className': 'Druid', 'level': 4},
];

const clericClasses = [
  {'classIndex': 'cleric', 'className': 'Cleric', 'level': 10},
];

const smiteSlots = [
  {'level': 1, 'max': 2, 'used': 0},
  {'level': 2, 'max': 1, 'used': 0},
];
