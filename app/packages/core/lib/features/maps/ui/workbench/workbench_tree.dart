import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/map_tree_controllers.dart';
import '../../data/models.dart';
import '../../domain/map_tree.dart';

MapTree workbenchTree(WidgetRef ref, String campaignId, List<MapSummary> maps, MapDetail? open) {
  final links = {...?ref.watch(mapLinksProvider(campaignId)).value};
  if (open != null) links[open.id] = mapLinksOf(open);
  return MapTree.build(
    [for (final m in maps) m.id],
    links,
    overrides: ref.watch(mapParentOverridesProvider(campaignId)),
  );
}
