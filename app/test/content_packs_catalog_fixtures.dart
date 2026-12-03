import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/catalog/catalog_provenance.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/content_packs/domain/campaign_content_pack.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

import 'content_packs_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/content_pack_fakes.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/fakes.dart';

ClassLevel _alchemistLevel(int level, int bombs, {List<Feature> features = const []}) => ClassLevel(
  level: level,
  profBonus: 2,
  spellSlots: [level + 1, 0, 0, 0, 0, 0, 0, 0, 0],
  classSpecific: {'bombs': bombs},
  features: features,
);

final alchemistDetail = ClassDetail(
  index: alchemistSummary.index,
  name: alchemistSummary.name,
  hitDie: 8,
  isSpellcaster: true,
  spellcastingAbility: 'int',
  source: examplePackId,
  provenance: const CatalogProvenance(book: 'Crónicas del Faro', edition: '2', page: '12'),
  description: const ['Una erudita que mezcla reactivos en plena batalla.'],
  subclassFlavor: 'Campo de estudio',
  subclassLevel: 3,
  savingThrows: const ['con', 'int'],
  skillChoices: const SkillChoices(choose: 2, from: ['arcana', 'medicine', 'nature']),
  startingEquipmentText: 'Útiles de alquimista y una daga.',
  spellcasting: const ClassSpellcasting(
    progression: 'table',
    preparation: 'prepared',
    ritual: true,
    focus: 'alchemists-supplies',
  ),
  multiclassing: const ClassMulticlassing(
    prerequisites: {'int': 13},
    armor: ['light'],
    tools: ['alchemists-supplies'],
    skills: 1,
  ),
  resources: const [
    ClassResource(key: 'bombs', name: 'Bombas', max: 'classSpecific:bombs', recharge: 'LongRest'),
    ClassResource(key: 'tonic', name: 'Tónico', max: 'mod:int', recharge: 'ShortRest'),
  ],
  levels: [
    _alchemistLevel(
      1,
      2,
      features: const [
        Feature(
          index: 'reinos-ejemplo-bombas',
          name: 'Bombas',
          description: ['Lanzas una bomba improvisada.'],
        ),
      ],
    ),
    _alchemistLevel(2, 3),
  ],
);

const fighterDetail = ClassDetail(
  index: 'fighter',
  name: 'Fighter',
  hitDie: 10,
  savingThrows: ['str', 'con'],
  skillChoices: SkillChoices(choose: 2, from: ['athletics', 'perception']),
  levels: [ClassLevel(level: 1)],
);

FakeCatalogRepository buildPackCatalog({Map<String, Set<String>>? enabled}) =>
    FakeCatalogRepository(
      classList: const [fighterSummary, alchemistSummary],
      classDetails: {'fighter': fighterDetail, alchemistSummary.index: alchemistDetail},
      raceList: const [humanSummary],
      raceDetails: const {
        'human': RaceDetail(
          index: 'human',
          name: 'Human',
          speed: 30,
          abilityBonuses: [AbilityBonus(ability: 'str', bonus: 1)],
          languages: ['Common'],
        ),
      },
      conditionList: const [
        Condition(index: 'blinded', name: 'Blinded', source: 'srd'),
        Condition(index: 'reinos-ejemplo-oxidado', name: 'Oxidado', source: examplePackId),
      ],
      ruleList: const [firearmsRule, variantRule],
      beastList: const [wolfBeast, golemBeast],
      sourceList: catalogSources,
      itemDetails: const {
        'pistol': ItemDetail(
          id: 'pistol',
          name: 'Pistola de ejemplo',
          category: 'Weapon',
          source: examplePackId,
          properties: ['Ammunition', 'Misfire'],
          system: {
            'special': 'Hace mucho ruido.',
            'firearm': {'reload': 4, 'misfire': 2},
          },
        ),
      },
      referenceEntries: const [
        ReferenceEntry(
          kind: 'weaponProperties',
          index: 'reinos-ejemplo-misfire',
          name: 'Misfire',
          description: ['Con ese resultado o menos en el d20, el arma se encasquilla.'],
          source: examplePackId,
        ),
      ],
      enabledPacks: enabled,
    );

typedef PackAppHandles = ({
  FakeCampaignContentPacksRepository packs,
  FakeCatalogRepository catalog,
  GoRouter router,
});

Future<PackAppHandles> pumpPackApp(
  WidgetTester tester, {
  required String location,
  CampaignRole role = CampaignRole.owner,
  List<CampaignContentPack> packs = const [srdCampaignPack, examplePack],
  Set<String> enabled = const {},
  FakeRealtimeHub? hub,
  FakeCharactersRepository? characters,
}) async {
  final enabledPacks = {
    'c1': {...enabled},
  };
  final contentPacks = FakeCampaignContentPacksRepository(packs: packs, enabled: enabledPacks);
  final catalog = buildPackCatalog(enabled: enabledPacks);
  final router = await pumpRealApp(
    tester,
    location: location,
    realtime: hub,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
      catalog: catalog,
      contentPacks: contentPacks,
      characters: characters,
    ),
  );
  return (packs: contentPacks, catalog: catalog, router: router);
}
