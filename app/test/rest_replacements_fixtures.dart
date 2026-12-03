import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';

const restReplacementOptionJson = <String, dynamic>{
  'index': 'politica-ejemplo-sena-d',
  'name': 'Seña D',
  'description': [],
  'prerequisitesText': null,
  'eligible': true,
  'reason': null,
  'spellLevel': null,
  'effectsPreview': [],
  'abilityIncrease': null,
  'spellCategory': null,
  'requirements': [],
  'trigger': null,
  'uses': null,
  'damageType': null,
  'setId': 'politica-ejemplo-senas',
  'cost': null,
  'requires': null,
  'removeSavingThrows': null,
  'itemId': null,
  'skillChoicesDelta': 0,
};

const restReplacementOptionFJson = <String, dynamic>{
  'index': 'politica-ejemplo-sena-f',
  'name': 'Seña F',
  'description': [],
  'prerequisitesText': null,
  'eligible': true,
  'reason': null,
  'spellLevel': null,
  'effectsPreview': [],
  'abilityIncrease': null,
  'spellCategory': null,
  'requirements': [],
  'trigger': null,
  'uses': null,
  'damageType': null,
  'setId': 'politica-ejemplo-senas',
  'cost': null,
  'requires': null,
  'removeSavingThrows': null,
  'itemId': null,
  'skillChoicesDelta': 0,
};

const restReplacementsJson = <String, dynamic>{
  'choices': [
    {
      'key': 'senas-descanso',
      'name': 'Señas',
      'kind': 'OptionSet',
      'choose': 0,
      'required': 0,
      'replace': {'policy': 'onRest', 'levels': null, 'rest': 'short', 'count': 2},
      'cumulative': false,
      'note': '',
      'subclassIndex': null,
      'setId': 'politica-ejemplo-senas',
      'freeText': false,
      'options': [restReplacementOptionJson, restReplacementOptionFJson],
      'known': [
        {'index': 'politica-ejemplo-sena-c', 'name': 'Seña C'},
        {'index': 'politica-ejemplo-sena-e', 'name': 'Seña E'},
      ],
      'warning': null,
      'alsoFrom': [],
      'requires': null,
    },
  ],
};

const atLevelsChoiceJson = <String, dynamic>{
  'key': 'senas-nivel',
  'name': 'Señas',
  'kind': 'OptionSet',
  'choose': 0,
  'required': 0,
  'replace': {
    'policy': 'atLevels',
    'levels': [4],
    'rest': null,
    'count': 1,
  },
  'cumulative': false,
  'note': '',
  'subclassIndex': null,
  'setId': 'politica-ejemplo-senas',
  'freeText': false,
  'options': [restReplacementOptionJson],
  'known': [
    {'index': 'politica-ejemplo-sena-a', 'name': 'Seña A'},
  ],
  'warning': null,
  'alsoFrom': [],
  'requires': null,
};

const pendingRestWithReplacementJson = <String, dynamic>{
  'id': 'cb52d6d6-1153-461b-a490-a3df0ec1d4be',
  'kind': 'Short',
  'hitDice': {},
  'requestedAt': '2026-12-03T21:02:29.748811+00:00',
  'replacements': [
    {
      'key': 'senas-descanso',
      'name': 'Señas',
      'selected': [
        {'index': 'politica-ejemplo-sena-d', 'name': 'Seña D'},
        {'index': 'politica-ejemplo-sena-f', 'name': 'Seña F'},
      ],
      'replaced': [
        {'index': 'politica-ejemplo-sena-c', 'name': 'Seña C'},
        {'index': 'politica-ejemplo-sena-e', 'name': 'Seña E'},
      ],
    },
  ],
};

class ReplacementsCharactersRepository extends FakeCharactersRepository {
  ReplacementsCharactersRepository({super.characters});

  final List<String> replacementKinds = [];

  final List<Map<String, Object?>> payloads = [];

  @override
  Future<List<LevelUpChoice>> restReplacements(String id, String kind) async {
    replacementKinds.add(kind);
    return kind == 'short'
        ? [
            for (final c in restReplacementsJson['choices'] as List)
              LevelUpChoice.fromJson(c as Map<String, dynamic>),
          ]
        : const [];
  }

  @override
  Future<RestRequest> requestRest(
    String id,
    String kind, {
    Map<String, Object?> payload = const {},
  }) {
    payloads.add(payload);
    return super.requestRest(id, kind, payload: payload);
  }
}
