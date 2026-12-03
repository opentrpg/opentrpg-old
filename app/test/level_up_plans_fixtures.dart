Map<String, dynamic> levelUpOptionJson(
  String index,
  String name, {
  bool eligible = true,
  String? reason,
  String? prerequisites,
  List<Map<String, dynamic>> effects = const [],
  Map<String, dynamic>? abilityIncrease,
  int? spellLevel,
  Map<String, dynamic>? cost,
  Map<String, dynamic>? requires,
}) => {
  'cost': cost,
  'requires': requires,
  'index': index,
  'name': name,
  'description': ['$name description.'],
  'prerequisitesText': prerequisites,
  'eligible': eligible,
  'reason': reason,
  'spellLevel': spellLevel,
  'effectsPreview': effects,
  'abilityIncrease': abilityIncrease,
};

const replaceEveryLevelJson = <String, dynamic>{
  'policy': 'everyLevel',
  'levels': null,
  'rest': null,
  'count': 1,
};

Map<String, dynamic> levelUpChoiceJson(
  String key,
  String name,
  String kind, {
  int choose = 1,
  int? required,
  String? subclassIndex,
  Map<String, dynamic>? replace,
  List<Map<String, dynamic>> options = const [],
  List<Map<String, dynamic>> known = const [],
}) => {
  'key': key,
  'name': name,
  'kind': kind,
  'choose': choose,
  'required': required ?? choose,
  'replace': replace,
  'cumulative': false,
  'note': '',
  'subclassIndex': subclassIndex,
  'setId': null,
  'freeText': false,
  'options': options,
  'known': known,
};

Map<String, dynamic> levelUpPlanJson({
  int targetLevel = 3,
  int classLevel = 3,
  List<Map<String, dynamic>> features = const [],
  List<Map<String, dynamic>> choices = const [],
}) => {
  'characterId': 'ch1',
  'currentLevel': targetLevel - 1,
  'targetLevel': targetLevel,
  'classIndex': 'fighter',
  'classLevel': classLevel,
  'hitDie': 10,
  'conModifier': 2,
  'classes': [
    {
      'classIndex': 'fighter',
      'name': 'Fighter',
      'allowed': true,
      'reason': null,
      'hitDie': 10,
      'isNew': false,
      'currentLevel': classLevel - 1,
      'subclassIndex': null,
    },
    {
      'classIndex': 'wizard',
      'name': 'Wizard',
      'allowed': false,
      'reason': 'Necesitas Inteligencia 13 (tienes 11).',
      'hitDie': 6,
      'isNew': true,
      'currentLevel': 0,
      'subclassIndex': null,
    },
  ],
  'automaticFeatures': features,
  'choices': choices,
  'spellcasting': null,
};

Map<String, dynamic> levelUpFeatureJson(String index, String name, {String? subclassIndex}) => {
  'classIndex': 'fighter',
  'subclassIndex': subclassIndex,
  'level': 3,
  'feature': {
    'index': index,
    'name': name,
    'description': ['$name description.'],
  },
};

Map<String, dynamic> archetypeLevelUpPlan() => levelUpPlanJson(
  features: [
    levelUpFeatureJson('martial-archetype', 'Martial Archetype'),
    levelUpFeatureJson('keen-edge', 'Keen Edge', subclassIndex: 'champion'),
    levelUpFeatureJson('drill-master', 'Drill Master', subclassIndex: 'tactician'),
  ],
  choices: [
    levelUpChoiceJson(
      'subclass',
      'Martial Archetype',
      'Subclass',
      options: [
        levelUpOptionJson('champion', 'Champion'),
        levelUpOptionJson('tactician', 'Tactician'),
      ],
    ),
    levelUpChoiceJson(
      'maneuvers',
      'Maneuvers',
      'OptionSet',
      choose: 3,
      subclassIndex: 'tactician',
      options: [
        levelUpOptionJson('feint', 'Feint'),
        levelUpOptionJson('parry', 'Parry'),
        levelUpOptionJson('sweep', 'Sweep'),
        levelUpOptionJson('rally', 'Rally'),
      ],
    ),
  ],
);

Map<String, dynamic> improvementLevelUpPlan() => levelUpPlanJson(
  targetLevel: 4,
  classLevel: 4,
  choices: [
    levelUpChoiceJson(
      'asi',
      'Ability Score Improvement',
      'AsiOrFeat',
      options: [
        levelUpOptionJson(
          'grappler',
          'Grappler',
          eligible: false,
          prerequisites: 'Fuerza 13',
          reason: 'Requiere Fuerza 13.',
        ),
        levelUpOptionJson(
          'sturdy',
          'Sturdy',
          abilityIncrease: {
            'amount': 1,
            'from': ['str', 'con'],
          },
          effects: [
            {
              'source': 'feature',
              'label': 'PG máx',
              'value': 4,
              'field': 'hitPointsMax',
              'before': 28,
              'after': 32,
              'condition': null,
            },
          ],
        ),
      ],
    ),
  ],
);
