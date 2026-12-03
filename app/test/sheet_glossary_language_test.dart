import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/i18n/glossary.dart';

const _sheetEs = {
  'feature': {
    'index': 'rage',
    'name': 'Furia',
    'classIndex': 'barbarian',
    'className': 'Bárbaro',
    'subclassIndex': null,
    'subclassName': null,
    'level': 1,
    'source': 'srd',
    'requirements': [
      {'label': 'Nivel 1 de Bárbaro', 'state': 'met', 'reason': null, 'source': null},
    ],
    'trigger': null,
    'uses': {
      'current': 2,
      'max': 2,
      'recharge': 'LongRest',
      'rechargeText': null,
      'maxBreakdown': {
        'total': 2,
        'parts': [
          {'source': 'feature', 'label': 'Rage (nivel 1), tabla desde el nivel 1', 'value': 2},
        ],
      },
    },
    'language': 'es',
  },
  'resource': {
    'id': '2d0fa205-7e1b-41bc-ba5e-a888645955e7',
    'key': 'rage',
    'name': 'Rage',
    'max': 2,
    'used': 0,
    'recharge': 'LongRest',
    'isAuto': true,
    'rollOnRest': null,
    'rolls': <Object>[],
    'rollsPending': false,
    'dice': null,
    'source': 'Rage (nivel 1)',
    'breakdown': {
      'total': 2,
      'parts': [
        {'source': 'feature', 'label': 'Rage (nivel 1), tabla desde el nivel 1', 'value': 2},
      ],
    },
    'options': <Object>[],
    'rechargeRoll': null,
    'sourceKind': 'feature',
    'sourceIndex': 'rage',
    'sourceDescription': null,
    'rechargeText': null,
    'timing': 'Any',
    'allows': <Object>[],
    'diceBreakdown': null,
    'regain': null,
    'spend': null,
    'playerRestore': false,
    'originalName': null,
    'language': 'en',
  },
};

const _sheetEn = {
  'feature': {
    'index': 'rage',
    'name': 'Rage',
    'classIndex': 'barbarian',
    'className': 'Barbarian',
    'subclassIndex': null,
    'subclassName': null,
    'level': 1,
    'source': 'srd',
    'requirements': [
      {'label': 'Level 1 of Barbarian', 'state': 'met', 'reason': null, 'source': null},
    ],
    'trigger': null,
    'uses': {
      'current': 2,
      'max': 2,
      'recharge': 'LongRest',
      'rechargeText': null,
      'maxBreakdown': {
        'total': 2,
        'parts': [
          {'source': 'feature', 'label': 'Rage (level 1), table from level 1', 'value': 2},
        ],
      },
    },
    'language': 'en',
  },
  'resource': {
    'id': '2d0fa205-7e1b-41bc-ba5e-a888645955e7',
    'key': 'rage',
    'name': 'Rage',
    'max': 2,
    'used': 0,
    'recharge': 'LongRest',
    'isAuto': true,
    'rollOnRest': null,
    'rolls': <Object>[],
    'rollsPending': false,
    'dice': null,
    'source': 'Rage (level 1)',
    'breakdown': {
      'total': 2,
      'parts': [
        {'source': 'feature', 'label': 'Rage (level 1), table from level 1', 'value': 2},
      ],
    },
    'options': <Object>[],
    'rechargeRoll': null,
    'sourceKind': 'feature',
    'sourceIndex': 'rage',
    'sourceDescription': null,
    'rechargeText': null,
    'timing': 'Any',
    'allows': <Object>[],
    'diceBreakdown': null,
    'regain': null,
    'spend': null,
    'playerRestore': false,
    'originalName': null,
    'language': 'en',
  },
};

Map<String, dynamic> _part(Map<String, Object?> sheet, String key) =>
    Map<String, dynamic>.from(sheet[key]! as Map);

void main() {
  test('the sheet features and resources read the language their name came out in', () {
    final translated = CharacterFeature.fromJson(_part(_sheetEs, 'feature'));
    final original = CharacterFeature.fromJson(_part(_sheetEn, 'feature'));
    final resource = CharacterResource.fromJson(_part(_sheetEs, 'resource'));

    expect((translated.name, translated.language), ('Furia', 'es'));
    expect((original.name, original.language), ('Rage', 'en'));
    expect((resource.name, resource.language, resource.originalName), ('Rage', 'en', null));
    expect(const CharacterFeat(index: 'sample-grip', name: 'Grip').language, isNull);
  });

  test('the glossary is skipped when the name came out in the device language', () {
    final translated = CharacterFeature.fromJson(_part(_sheetEs, 'feature'));
    expect(
      featureName(translated.name, contentLanguage: translated.language, language: 'es'),
      'Furia',
    );
    expect(featureName('Rage', contentLanguage: 'es', language: 'es'), 'Rage');
    expect(featureName('Rage', contentLanguage: 'en', language: 'es'), 'Furia');
    expect(featureName('Rage', language: 'es'), 'Furia');
    expect(featureName('Rage', contentLanguage: 'en', translated: true, language: 'es'), 'Rage');
    expect(featureName('Rage', contentLanguage: 'en'), 'Rage');
  });
}
