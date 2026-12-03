import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';
import 'package:opentrpg_core/features/compendium/ui/compendium_page.dart';
import 'package:opentrpg_dnd5e/catalog/data/catalog_repository.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'helpers/catalog_fakes.dart';
import 'helpers/fakes.dart';

final wizardCatalog = ClassSummary(
  index: 'wizard',
  name: 'Wizard',
  hitDie: 6,
  isSpellcaster: true,
  spellcastingAbility: 'int',
);

SpellDetail fireballDetailCatalog() => const SpellDetail(
  index: 'fireball',
  name: 'Fireball',
  level: 3,
  school: 'Evocation',
  castingTime: '1 action',
  range: '150 feet',
  components: ['V', 'S', 'M'],
  material: 'a tiny ball of bat guano and sulfur',
  duration: 'Instantaneous',
  classes: ['Sorcerer', 'Wizard'],
  description: [
    'A bright streak flashes from your pointing finger.',
    'The fire spreads around corners.',
  ],
  higherLevel: ['The damage increases by 1d6 for each slot level above 3rd.'],
);

ClassDetail wizardDetailCatalog() => ClassDetail(
  index: 'wizard',
  name: 'Wizard',
  hitDie: 6,
  isSpellcaster: true,
  spellcastingAbility: 'int',
  savingThrows: const ['int', 'wis'],
  levels: [
    const ClassLevel(
      level: 1,
      profBonus: 2,
      cantripsKnown: 3,
      spellSlots: [2, 0, 0, 0, 0, 0, 0, 0, 0],
      features: [
        Feature(
          index: 'arcane-recovery',
          name: 'Arcane Recovery',
          level: 1,
          description: ['You can regain some spell slots.'],
        ),
      ],
    ),
    const ClassLevel(
      level: 2,
      profBonus: 2,
      cantripsKnown: 3,
      spellSlots: [3, 0, 0, 0, 0, 0, 0, 0, 0],
    ),
  ],
);

ClassDetail fighterDetailCatalog() => ClassDetail.fromJson(fighterJsonCatalog);

const fighterJsonCatalog = <String, dynamic>{
  'index': 'fighter',
  'name': 'Fighter',
  'hitDie': 10,
  'subclassFlavor': 'Martial Archetype',
  'levels': <Object>[],
  'subclasses': [
    {
      'index': 'champion',
      'name': 'Champion',
      'flavor': 'Martial Archetype',
      'description': ['The archetypal Champion focuses on raw physical power.'],
      'levels': [
        {
          'level': 3,
          'features': [
            {
              'index': 'improved-critical',
              'name': 'Improved Critical',
              'classIndex': 'fighter',
              'subclassIndex': 'champion',
              'level': 3,
              'description': ['Your weapon attacks score a critical hit on a 19 or 20.'],
            },
          ],
        },
        {
          'level': 2,
          'features': [
            {
              'index': 'bonus-proficiency',
              'name': 'Bonus Proficiency',
              'classIndex': 'fighter',
              'subclassIndex': 'champion',
              'level': 2,
              'description': ['You gain proficiency in one skill.'],
            },
          ],
        },
      ],
    },
  ],
};

Widget scopeCatalog(FakeCatalogRepository repository, Widget child) => ProviderScope(
  overrides: [catalogRepositoryProvider.overrideWithValue(repository), dnd5eSystemsOverride()],
  child: child,
);

FakeCatalogRepository repositoryCatalog({
  List<SpellSummary>? spells,
  List<CatalogSource>? sources,
}) => FakeCatalogRepository(
  sourceList: sources ?? const [CatalogSource(id: 'srd', name: 'SRD 5.1')],
  spellList:
      spells ??
      [
        makeSpell(),
        makeSpell(index: 'magic-missile', name: 'Magic Missile', level: 1),
        makeSpell(index: 'light', name: 'Light', level: 0, school: 'Evocation'),
      ],
  itemList: [
    makeItem(),
    makeItem(id: 'i2', name: 'Potion of Healing', category: 'Consumable'),
  ],
  classList: [
    wizardCatalog,
    const ClassSummary(index: 'barbarian', name: 'Barbarian', hitDie: 12),
  ],
  classDetails: {'wizard': wizardDetailCatalog()},
  spellDetails: {'fireball': fireballDetailCatalog()},
  raceList: const [RaceSummary(index: 'elf', name: 'Elf', speed: 30, size: 'Medium')],
  conditionList: const [
    Condition(index: 'blinded', name: 'Blinded', description: ['A blinded creature cannot see.']),
  ],
);

Future<void> pumpCompendiumCatalog(WidgetTester tester, FakeCatalogRepository repository) async {
  await tester.pumpWidget(
    scopeCatalog(
      repository,
      const MaterialApp(
        localizationsDelegates: CoreLocalizations.localizationsDelegates,
        home: CompendiumPage(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

const networkMessage = 'Could not connect to the server. Check your connection.';
