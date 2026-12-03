import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

import 'helpers/character_fakes.dart';

const hiddenArgs = (campaignId: 'c1', ownerUserId: null);

Map<String, dynamic> hiddenOption(String index, String name, {Map<String, String>? requires}) => {
  'index': index,
  'name': name,
  'eligible': true,
  'description': <String>[],
  'requires': ?requires,
};

List<Map<String, dynamic>> hiddenClassPlan({
  List<String> expertise = const ['athletics', 'arcana'],
  List<String> gated = const ['stealth'],
}) => [
  makeOriginChoiceJson(
    key: 'class.skills',
    name: 'Habilidades (clase)',
    kind: 'Skill',
    source: 'class',
    classIndex: 'rogue',
    level: 1,
    options: [hiddenOption('stealth', 'Stealth'), hiddenOption('deception', 'Deception')],
  ),
  makeOriginChoiceJson(
    key: 'class.expertise',
    name: 'Pericia',
    kind: 'Expertise',
    source: 'class',
    classIndex: 'rogue',
    level: 1,
    options: [
      for (final s in expertise) hiddenOption(s, s),
      for (final s in gated)
        hiddenOption(s, s, requires: {'choiceKey': 'class.skills', 'index': s}),
    ],
  ),
  makeOriginChoiceJson(
    key: 'class.style',
    name: 'Estilo',
    kind: 'OptionSet',
    source: 'class',
    classIndex: 'rogue',
    level: 1,
    options: [hiddenOption('estilo-arma', 'Con arma'), hiddenOption('estilo-defensa', 'Defensivo')],
  ),
  makeOriginChoiceJson(
    key: 'class.style-weapon',
    name: 'Arma del estilo',
    kind: 'Weapon',
    source: 'class',
    classIndex: 'rogue',
    level: 1,
    requires: {'choiceKey': 'class.style', 'index': 'estilo-arma'},
    options: [hiddenOption('longsword', 'Longsword')],
  ),
];

const rogueClass = ClassDetail(
  index: 'rogue',
  name: 'Rogue',
  hitDie: 8,
  savingThrows: ['dex', 'int'],
  skillChoices: SkillChoices(choose: 1, from: ['stealth', 'deception']),
  levels: [ClassLevel(level: 1)],
  hasLevelOneChoices: true,
);

Map<String, List<String>> hiddenPicks(WizardState state) => {
  for (final a in state.toOriginAnswers()) a.key: a.selected,
};

Map<String, dynamic> hiddenLevelUpChoice(
  String key,
  String name,
  String kind, {
  int choose = 1,
  String? subclassIndex,
  Map<String, String>? requires,
  List<Map<String, dynamic>> options = const [],
  String note = '',
}) => {
  'key': key,
  'name': name,
  'kind': kind,
  'choose': choose,
  'required': choose,
  'replaces': false,
  'cumulative': false,
  'note': note,
  'subclassIndex': subclassIndex,
  'setId': null,
  'freeText': false,
  'options': options,
  'known': const <Map<String, dynamic>>[],
  'requires': ?requires,
};

Map<String, dynamic> hiddenLevelUpPlan(List<Map<String, dynamic>> choices) => {
  'characterId': 'ch1',
  'currentLevel': 2,
  'targetLevel': 3,
  'classIndex': 'rogue',
  'classLevel': 3,
  'hitDie': 8,
  'conModifier': 1,
  'classes': [
    {
      'classIndex': 'rogue',
      'name': 'Rogue',
      'allowed': true,
      'reason': null,
      'hitDie': 8,
      'isNew': false,
      'currentLevel': 2,
      'subclassIndex': null,
    },
  ],
  'automaticFeatures': const <Map<String, dynamic>>[],
  'choices': choices,
  'spellcasting': null,
};

List<Map<String, dynamic>> hiddenLevelUpChoices() => [
  hiddenLevelUpChoice('skills', 'Habilidad', 'Skill', options: [hiddenOption('arcana', 'Arcana')]),
  hiddenLevelUpChoice(
    'expertise',
    'Pericia',
    'Expertise',
    options: [
      hiddenOption('athletics', 'Athletics'),
      hiddenOption('arcana', 'Arcana', requires: {'choiceKey': 'skills', 'index': 'arcana'}),
    ],
  ),
  hiddenLevelUpChoice(
    'style',
    'Estilo',
    'OptionSet',
    options: [hiddenOption('estilo-arma', 'Con arma'), hiddenOption('estilo-defensa', 'Defensivo')],
  ),
  hiddenLevelUpChoice(
    'style-weapon',
    'Arma del estilo',
    'Weapon',
    requires: {'choiceKey': 'style', 'index': 'estilo-arma'},
    options: [hiddenOption('longsword', 'Longsword')],
  ),
];
