import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/content_packs/domain/campaign_content_pack.dart';
import 'package:opentrpg_dnd5e/catalog/data/beast_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';

const examplePackId = 'reinos-ejemplo';
const bestiaryPackId = 'bestiario-ejemplo';

const examplePack = CampaignContentPack(
  id: examplePackId,
  name: 'Reinos de Ejemplo',
  version: '1.0.0',
);
const bestiaryPack = CampaignContentPack(
  id: bestiaryPackId,
  name: 'Bestiario de Ejemplo',
  version: '0.3.0',
);
const packNeedingBestiary = CampaignContentPack(
  id: examplePackId,
  name: 'Reinos de Ejemplo',
  version: '1.0.0',
  requires: [bestiaryPackId],
);

const catalogSources = [
  CatalogSource(id: 'srd', name: 'SRD 5.1', isBase: true),
  CatalogSource(id: examplePackId, name: 'Reinos de Ejemplo', version: '1.0.0'),
];

const fighterSummary = ClassSummary(index: 'fighter', name: 'Fighter', hitDie: 10, source: 'srd');
const alchemistSummary = ClassSummary(
  index: 'reinos-ejemplo-alquimista',
  name: 'Alquimista de Ejemplo',
  hitDie: 8,
  isSpellcaster: true,
  spellcastingAbility: 'int',
  source: examplePackId,
);

const humanSummary = RaceSummary(
  index: 'human',
  name: 'Human',
  speed: 30,
  abilityBonuses: [AbilityBonus(ability: 'str', bonus: 1)],
);

const firearmsRule = Rule(
  index: 'reinos-ejemplo-armas-de-fuego',
  title: 'Armas de fuego de ejemplo',
  category: 'equipment',
  tags: ['pólvora'],
  source: examplePackId,
  body: ['Un arma de fuego se **encasquilla** con un fallo.', 'Recargarla es una acción.'],
);

const variantRule = Rule(
  index: 'reinos-ejemplo-niveles-auxiliares',
  title: 'Niveles auxiliares de ejemplo',
  category: 'variant',
  source: examplePackId,
  body: ['Texto de la variante.'],
);

const wolfBeast = Beast(
  index: 'wolf',
  name: 'Wolf',
  size: 'Medium',
  challengeRating: 0.25,
  challengeRatingText: '1/4',
  armorClass: 13,
  hitPoints: 11,
  speeds: {'walk': 40},
  source: 'srd',
);

const golemBeast = Beast(
  index: 'reinos-ejemplo-golem-de-cobre',
  name: 'Gólem de cobre',
  size: 'Large',
  type: 'construct',
  subtype: 'ejemplo',
  challengeRating: 5,
  challengeRatingText: '5',
  armorClass: 17,
  hitPoints: 93,
  speeds: {'walk': 30},
  source: examplePackId,
  actions: [BeastAction(name: 'Golpe', description: 'Ataque cuerpo a cuerpo.', attackBonus: 7)],
  reactions: [BeastAction(name: 'Desvío', description: 'Desvía un proyectil.')],
  legendaryActions: [BeastAction(name: 'Pisotón', description: 'Golpea el suelo.')],
);

Future<void> tapAndSettle(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapByKey(WidgetTester tester, String key) =>
    tapAndSettle(tester, find.byKey(Key(key)));

Future<void> openCompendiumTab(WidgetTester tester, String id) => tapByKey(tester, 'tab-$id');
