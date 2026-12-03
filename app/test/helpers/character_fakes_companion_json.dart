Map<String, dynamic> makeCompanionFeatureJson({
  double maxChallengeRating = 0.25,
  String maxChallengeRatingText = '1/4',
  List<String> sizes = const ['Small', 'Medium'],
}) => {
  'featureIndex': 'compas-ejemplo-familiar',
  'featureName': 'Familiar de ejemplo',
  'classIndex': 'wizard',
  'classLevel': 2,
  'creatures': {
    'indexes': <String>[],
    'filter': {
      'types': ['beast'],
      'maxChallengeRating': maxChallengeRating,
      'maxChallengeRatingText': maxChallengeRatingText,
      'sizes': sizes,
    },
    'options': <Object>[],
  },
  'abilityChoice': null,
  'stats': {
    'hitPoints': 'self:hp+2*owner:classLevel',
    'armorClass': 'self:ac+owner:prof',
    'attackBonus': 'owner:spellAttack',
    'damageBonus': 'owner:prof',
    'saves': 'owner:prof',
  },
  'abilityImprovements': false,
  'archetypes': <Object>[],
  'group': {
    'maxCount': 1,
    'maxCountText': null,
    'challengeBudget': null,
    'challengeBudgetText': null,
  },
  'features': <Object>[],
};

Map<String, dynamic> makeCompanionJson({
  String beastIndex = 'wolf',
  String beastName = 'Wolf',
  String name = 'Ceniza',
  int hitPointsCurrent = 12,
}) => {
  'id': 'cp1',
  'beastIndex': beastIndex,
  'beastName': beastName,
  'name': name,
  'size': 'Medium',
  'challengeRatingText': '1/4',
  'hitPointsCurrent': hitPointsCurrent,
  'hitPointsMax': 12,
  'armorClass': 15,
  'speeds': {
    'walk': {'value': 40, 'tags': <String>[]},
  },
  'abilities': {'str': 12, 'dex': 15, 'con': 12, 'int': 3, 'wis': 12, 'cha': 6},
  'savingThrows': <String, int>{},
  'skills': {'perception': 5, 'stealth': 6},
  'senses': <String, String>{},
  'passivePerception': 15,
  'attacks': [
    {
      'name': 'Multiattack',
      'description': 'Two bites.',
      'damage': <Object>[],
      'isMultiattack': true,
    },
    {
      'name': 'Bite',
      'description': 'Melee Weapon Attack.',
      'attackBonus': 6,
      'attackBreakdown': {
        'total': 6,
        'parts': [
          {'source': 'base', 'label': 'Ataque de la bestia', 'value': 4},
          {'source': 'proficiency', 'label': 'Competencia del personaje', 'value': 2},
        ],
      },
      'damage': [
        {'dice': '2d4+4', 'type': 'Piercing'},
      ],
      'damageBreakdown': {
        'total': 4,
        'parts': [
          {'source': 'base', 'label': 'Daño de la bestia', 'value': 2},
          {'source': 'proficiency', 'label': 'Competencia del personaje', 'value': 2},
        ],
      },
      'isMultiattack': false,
    },
  ],
  'breakdowns': {
    'armorClass': {
      'total': 15,
      'parts': [
        {'source': 'base', 'label': 'CA de la bestia', 'value': 13},
        {'source': 'proficiency', 'label': 'Competencia del personaje', 'value': 2},
      ],
    },
    'hitPointsMax': {
      'total': 12,
      'parts': [
        {'source': 'base', 'label': 'PG de la bestia', 'value': 11},
        {'source': 'class', 'label': '4 × Nivel de explorador (3)', 'value': 1},
      ],
    },
    'skill.perception': {
      'total': 5,
      'parts': [
        {'source': 'base', 'label': 'Bonificador de la bestia', 'value': 3},
        {'source': 'proficiency', 'label': 'Competencia del personaje', 'value': 2},
      ],
    },
  },
  'beastMissing': false,
};
