import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/content/content_visibility.dart';
import 'package:opentrpg_core/features/library/data/models.dart';
import 'package:opentrpg_core/features/lore/data/models.dart';
import 'package:opentrpg_core/features/maps/data/fog.dart';
import 'package:opentrpg_core/features/maps/ui/map_viewer_page.dart';

import 'helpers/content_fakes.dart';

final shownLore = [
  makeLore(id: 'l1', title: 'Valle del Norte'),
  makeLore(
    id: 'l2',
    title: 'Secreto del Culto',
    category: LoreCategory.faction,
    visibility: ContentVisibility.dmOnly,
  ),
  makeLore(id: 'l3', title: 'Reina Mara', category: LoreCategory.npc),
];

final loreEntries = [
  makeLore(id: 'l1', title: 'Valle del Norte'),
  makeLore(
    id: 'l2',
    title: 'Reina Mara',
    category: LoreCategory.npc,
    visibility: ContentVisibility.dmOnly,
  ),
];

final loreContent = {
  'l1': 'Un valle frío.',
  'l2': 'Gobierna desde el [[valle-del-norte]] y teme a [[nadie-conocido]].',
};

final mapWithPins = makeMap(
  pins: [
    makePin(id: 'p1', title: 'Fortaleza', note: 'Una **vieja** torre.', loreEntryId: 'l1'),
    makePin(id: 'p2', title: 'Alijo secreto', x: 0.7, visibility: ContentVisibility.dmOnly),
  ],
);

final libraryDocs = [
  makeDocument(id: 'd1', title: 'Reglas básicas', isSystem: true),
  makeDocument(
    id: 'd2',
    title: 'La Mina Perdida',
    category: LibraryCategory.adventure,
    description: 'Aventura para nivel 1',
  ),
];

final halfFogImage = MapFogImage(grayPng(20, 10, (x, _) => x < 10 ? 255 : 0), etag: '"fog-3"');
final foggyMap = makeMap(
  fogVersion: 3,
  pins: [
    makePin(id: 'p1', title: 'Cueva', x: 0.25),
    makePin(id: 'p2', title: 'Alijo', x: 0.7, visibility: ContentVisibility.dmOnly),
    makePin(id: 'p3', title: 'Pueblo', x: 0.75),
  ],
);

FogLayer fogLayerOf(WidgetTester tester) =>
    tester.widget<FogLayer>(find.byKey(const Key('map-fog')));
