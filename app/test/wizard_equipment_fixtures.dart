import 'package:opentrpg_dnd5e/catalog/data/models.dart';

const wizardSkillsOfClass = SkillChoices(
  choose: 2,
  from: ['arcana', 'history', 'insight', 'investigation', 'medicine', 'religion'],
);

const fighterStartingEquipment = StartingEquipment(
  fixed: [
    StartingItem(
      item: 'explorers-pack',
      templateId: 'explorers-pack',
      name: "Explorer's Pack",
      contents: [StartingItem(item: 'rope', templateId: 'rope', name: 'Rope', quantity: 1)],
    ),
    StartingItem(item: 'dagger', templateId: 'dagger', name: 'Dagger', quantity: 2),
  ],
  choices: [
    StartingEquipmentChoice(
      description: '(a) chain mail or (b) leather armor',
      options: [
        StartingEquipmentOption(
          label: 'Chain mail',
          items: [StartingItem(item: 'chain-mail', templateId: 'chain-mail', name: 'Chain Mail')],
        ),
        StartingEquipmentOption(
          label: 'Leather armor',
          items: [StartingItem(item: 'leather', templateId: 'leather', name: 'Leather Armor')],
        ),
      ],
    ),
    StartingEquipmentChoice(
      description: '(a) a martial weapon and a shield or (b) two martial weapons',
      options: [
        StartingEquipmentOption(
          label: 'A martial weapon and a shield',
          items: [StartingItem(item: 'shield', templateId: 'shield', name: 'Shield')],
          categories: [StartingCategoryPick(category: 'martial-weapons', name: 'Martial Weapons')],
        ),
        StartingEquipmentOption(
          label: 'Two martial weapons',
          categories: [
            StartingCategoryPick(category: 'martial-weapons', name: 'Martial Weapons', choose: 2),
          ],
        ),
      ],
    ),
  ],
  gold: StartingGold(dice: '5d4', multiplier: 10),
);

const acolyteStartingEquipment = StartingEquipment(
  fixed: [StartingItem(item: 'holy-symbol', templateId: 'holy-symbol', name: 'Holy Symbol')],
  fixedGoldCp: 1500,
);
