import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';

const _armorChoice = StartingEquipmentChoice(
  description: '(a) leather armor or (b) chain mail (if proficient)',
  options: [
    StartingEquipmentOption(
      label: 'Leather Armor',
      items: [StartingItem(item: 'leather-armor', templateId: 't-leather', name: 'Leather Armor')],
    ),
    StartingEquipmentOption(
      label: 'Chain Mail (if proficient)',
      items: [StartingItem(item: 'chain-mail', templateId: 't-chain', name: 'Chain Mail')],
      proficiencies: ['chain-mail', 'heavy-armor', 'all-armor'],
    ),
  ],
);

const _weaponChoice = StartingEquipmentChoice(
  description: '(a) a mace or (b) a warhammer (if proficient)',
  options: [
    StartingEquipmentOption(
      label: 'Mace',
      items: [StartingItem(item: 'mace', templateId: 't-mace', name: 'Mace')],
    ),
    StartingEquipmentOption(
      label: 'Warhammer (if proficient)',
      items: [StartingItem(item: 'warhammer', templateId: 't-hammer', name: 'Warhammer')],
      proficiencies: ['warhammer', 'warhammers', 'martial-weapons'],
    ),
  ],
);

ClassDetail _cleric(List<String> proficiencies) => ClassDetail(
  index: 'cleric',
  name: 'Cleric',
  hitDie: 8,
  levels: const [ClassLevel(level: 1)],
  proficiencies: proficiencies,
  startingEquipment: const StartingEquipment(choices: [_armorChoice, _weaponChoice]),
);

void main() {
  test('options marked if proficient are read from the catalog', () {
    final option = StartingEquipmentOption.fromJson({
      'label': 'Chain Mail (if proficient)',
      'items': const [],
      'categories': const [],
      'proficiencies': ['heavy-armor', 'all-armor'],
    });
    expect(option.proficiencies, ['heavy-armor', 'all-armor']);
    expect(
      RaceDetail.fromJson({
        'index': 'dwarf',
        'name': 'Dwarf',
        'grants': {
          'armor': const [],
          'weapons': ['battleaxes', 'warhammers'],
        },
      }).grantedProficiencies,
      ['battleaxes', 'warhammers'],
    );
  });

  test('an option that needs a missing proficiency is not offered nor counted', () {
    final cleric = WizardState(
      classDetail: _cleric(const ['Light Armor', 'Medium Armor', 'Shields', 'Simple Weapons']),
      equipmentMode: EquipmentMode.kit,
      equipmentOptions: const {
        0: {1},
        1: {1},
      },
    );

    expect(cleric.isEquipmentOptionOffered(_armorChoice.options[0]), isTrue);
    expect(cleric.isEquipmentOptionOffered(_armorChoice.options[1]), isFalse);
    expect(cleric.isEquipmentOptionOffered(_weaponChoice.options[1]), isFalse);
    expect(cleric.completedChoices, 0);
    expect(cleric.startingLines, isEmpty);

    final fighter = cleric.copyWith(classDetail: _cleric(const ['All armor', 'Martial Weapons']));
    expect(fighter.isEquipmentOptionOffered(_armorChoice.options[1]), isTrue);
    expect(fighter.startingLines.map((l) => l.templateId), ['t-chain', 't-hammer']);

    final dwarf = cleric.copyWith(
      race: const RaceDetail(index: 'dwarf', name: 'Dwarf', grantedProficiencies: ['warhammers']),
    );
    expect(dwarf.isEquipmentOptionOffered(_weaponChoice.options[1]), isTrue);
    expect(dwarf.isEquipmentOptionOffered(_armorChoice.options[1]), isFalse);
  });

  test('a subclass that grants heavy armor at level 1 is offered the chain mail', () {
    final life = Subclass.fromJson({
      'index': 'life',
      'name': 'Life',
      'levels': [
        {
          'level': 1,
          'features': const [],
          'grants': {
            'armor': ['heavy-armor'],
            'weapons': const [],
          },
        },
        {'level': 2, 'features': const [], 'grants': null},
      ],
    });
    expect(life.grantedProficiencies, {
      1: ['heavy-armor'],
    });

    final cleric = WizardState(
      classDetail: ClassDetail(
        index: 'cleric',
        name: 'Cleric',
        hitDie: 8,
        levels: const [ClassLevel(level: 1)],
        proficiencies: const ['Light Armor', 'Medium Armor', 'Shields', 'Simple Weapons'],
        subclasses: [life],
        startingEquipment: const StartingEquipment(choices: [_armorChoice, _weaponChoice]),
      ),
      equipmentMode: EquipmentMode.kit,
    );

    expect(cleric.isEquipmentOptionOffered(_armorChoice.options[1]), isFalse);
    expect(
      cleric.copyWith(subclassIndex: 'life').isEquipmentOptionOffered(_armorChoice.options[1]),
      isTrue,
    );
    expect(
      cleric.copyWith(subclassIndex: 'life').isEquipmentOptionOffered(_weaponChoice.options[1]),
      isFalse,
    );
  });
}
