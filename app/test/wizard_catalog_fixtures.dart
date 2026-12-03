import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'grant_group_fixtures.dart';
import 'helpers/catalog_fakes.dart';
import 'wizard_equipment_fixtures.dart';

FakeCatalogRepository wizardCatalog({bool structured = false}) => FakeCatalogRepository(
  classList: const [
    ClassSummary(index: 'cleric', name: 'Cleric', hitDie: 8, isSpellcaster: true),
    ClassSummary(index: 'fighter', name: 'Fighter', hitDie: 10),
    ClassSummary(
      index: 'wizard',
      name: 'Wizard',
      hitDie: 6,
      isSpellcaster: true,
      spellcastingAbility: 'int',
    ),
  ],
  classDetails: {
    'cleric': const ClassDetail(
      index: 'cleric',
      name: 'Cleric',
      hitDie: 8,
      isSpellcaster: true,
      spellcastingAbility: 'wis',
      preparedAtLevelOne: (base: 1, abilities: ['wis']),
      subclassLevel: 1,
      savingThrows: ['wis', 'cha'],
      skillChoices: SkillChoices(choose: 2, from: ['history', 'insight', 'medicine']),
      subclasses: [Subclass(index: 'life', name: 'Life Domain')],
      levels: [
        ClassLevel(level: 1, cantripsKnown: 3, spellSlots: [2, 0, 0, 0, 0, 0, 0, 0, 0]),
      ],
    ),
    'fighter': ClassDetail(
      index: 'fighter',
      name: 'Fighter',
      hitDie: 10,
      savingThrows: const ['str', 'con'],
      skillChoices: const SkillChoices(choose: 2, from: ['athletics', 'perception', 'survival']),
      startingEquipmentText: 'Chain mail, a martial weapon and a shield.',
      startingEquipment: structured ? fighterStartingEquipment : null,
      levels: const [ClassLevel(level: 1)],
    ),
    'wizard': const ClassDetail(
      index: 'wizard',
      name: 'Wizard',
      hitDie: 6,
      isSpellcaster: true,
      spellcastingAbility: 'int',
      preparedAtLevelOne: (base: 1, abilities: ['int']),
      spellbookStartingSpells: 6,
      savingThrows: ['int', 'wis'],
      skillChoices: wizardSkillsOfClass,
      startingEquipmentText: 'A quarterstaff and a spellbook.',
      levels: [
        ClassLevel(level: 1, cantripsKnown: 3, spellSlots: [2, 0, 0, 0, 0, 0, 0, 0, 0]),
      ],
    ),
  },
  raceList: const [
    RaceSummary(
      index: 'elf',
      name: 'Elf',
      speed: 30,
      abilityBonuses: [AbilityBonus(ability: 'dex', bonus: 2)],
      subraceIndexes: ['high-elf'],
    ),
    RaceSummary(
      index: 'human',
      name: 'Human',
      speed: 30,
      abilityBonuses: [AbilityBonus(ability: 'str', bonus: 1)],
    ),
  ],
  raceDetails: {
    'elf': const RaceDetail(
      index: 'elf',
      name: 'Elf',
      speed: 30,
      abilityBonuses: [AbilityBonus(ability: 'dex', bonus: 2)],
      languages: ['Common', 'Elvish'],
      subraces: [
        Subrace(
          index: 'high-elf',
          name: 'High Elf',
          description: ['A keen mind and a mastery of basic magic.'],
          abilityBonuses: [AbilityBonus(ability: 'int', bonus: 1)],
          traits: [Trait(index: 'elf-weapon-training', name: 'Elf Weapon Training')],
        ),
      ],
    ),
    'human': const RaceDetail(
      index: 'human',
      name: 'Human',
      speed: 30,
      abilityBonuses: [AbilityBonus(ability: 'str', bonus: 1)],
      languages: ['Common'],
    ),
  },
  backgroundList: [
    Background(
      index: 'acolyte',
      name: 'Acolyte',
      choices: OriginChoiceSpec.fromJson(acolyteChoicesJson),
      startingEquipmentText: 'A holy symbol and a prayer book.',
      startingEquipment: structured ? acolyteStartingEquipment : null,
      featureName: 'Shelter of the Faithful',
      featureDescription: const ['You command the respect of those who share your faith.'],
    ),
  ],
  skillList: const [
    Skill(
      index: 'arcana',
      name: 'Arcana',
      ability: 'INT',
      description: ['Your Intelligence (Arcana) check measures your lore.'],
    ),
  ],
  referenceEntries: const [
    ReferenceEntry(
      kind: 'languages',
      index: 'elvish',
      name: 'Elvish',
      description: ['Standard; Script: Elvish'],
    ),
  ],
  equipmentCategories: const {
    'martial-weapons': EquipmentCategory(
      index: 'martial-weapons',
      name: 'Martial Weapons',
      items: [
        EquipmentCategoryItem(templateId: 'battleaxe', index: 'battleaxe', name: 'Battleaxe'),
        EquipmentCategoryItem(templateId: 'halberd', index: 'halberd', name: 'Halberd'),
        EquipmentCategoryItem(templateId: 'longsword', index: 'longsword', name: 'Longsword'),
      ],
    ),
  },
  spellDetails: const {
    'fire-bolt': SpellDetail(
      index: 'fire-bolt',
      name: 'Fire Bolt',
      level: 0,
      school: 'Evocation',
      description: ['You hurl a mote of fire at a creature or object within range.'],
    ),
  },
  itemDetails: const {
    'dagger': ItemDetail(id: 'dagger', name: 'Dagger', category: 'Weapon', cost: 200),
    'longsword': ItemDetail(id: 'longsword', name: 'Longsword', category: 'Weapon', cost: 1500),
  },
  spellList: [
    makeSpell(index: 'fire-bolt', name: 'Fire Bolt', level: 0),
    makeSpell(index: 'light', name: 'Light', level: 0),
    makeSpell(index: 'mage-hand', name: 'Mage Hand', level: 0),
    makeSpell(index: 'ray-of-frost', name: 'Ray of Frost', level: 0),
    makeSpell(index: 'magic-missile', name: 'Magic Missile', level: 1),
    makeSpell(index: 'shield', name: 'Shield', level: 1),
  ],
);
