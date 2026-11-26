import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_preferences.dart';
import 'maps_controllers.dart';
import 'maps_repository.dart';
import 'models.dart';

/// For each map of the campaign [campaignId], the maps its pins lead to (in
/// the order of the pins): what the tree of maps is deduced from. A map that
/// cannot be loaded counts as one without links.
final mapLinksProvider = FutureProvider.autoDispose.family<Map<String, List<String>>, String>((
  ref,
  campaignId,
) async {
  final maps = await ref.watch(mapsControllerProvider(campaignId).future);
  final repository = ref.watch(mapsRepositoryProvider);
  final details = await Future.wait([
    for (final map in maps) repository.get(map.id).then<MapDetail?>((d) => d, onError: (_) => null),
  ]);
  return {
    for (final detail in details)
      if (detail != null) detail.id: mapLinksOf(detail),
  };
});

/// The maps the pins of [map] lead to, in the order of the pins.
List<String> mapLinksOf(MapDetail map) => [
  for (final pin in map.pins) ?pin.linkedMapId,
];

/// Preference key of the parents picked by hand for the maps of a campaign.
String mapParentsKey(String campaignId) => 'maps.$campaignId.parents';

/// The parents the DM picked by hand for the maps of [campaignId] on this
/// device (map id → parent id, `''` = at the top), over the ones deduced from
/// the pins. Kept in `shared_preferences`, like the other conveniences of the
/// device; only for this session when there is no storage.
class MapParentOverrides extends Notifier<Map<String, String>> {
  MapParentOverrides(this.campaignId);

  final String campaignId;

  @override
  Map<String, String> build() {
    final raw = ref.read(localPreferencesProvider)?.getString(mapParentsKey(campaignId));
    if (raw == null) return const {};
    try {
      return (jsonDecode(raw) as Map).map((k, v) => MapEntry(k as String, v as String));
    } on Object {
      return const {};
    }
  }

  /// Hangs [mapId] from [parentId] (`''`: at the top); null goes back to what
  /// the pins say.
  void pick(String mapId, String? parentId) {
    final next = {...state};
    if (parentId == null) {
      next.remove(mapId);
    } else {
      next[mapId] = parentId;
    }
    state = next;
    ref.read(localPreferencesProvider)?.setString(mapParentsKey(campaignId), jsonEncode(next)).ignore();
  }
}

final mapParentOverridesProvider =
    NotifierProvider.family<MapParentOverrides, Map<String, String>, String>(MapParentOverrides.new);
