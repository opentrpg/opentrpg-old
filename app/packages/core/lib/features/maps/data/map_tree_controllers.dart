import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_preferences.dart';
import 'maps_controllers.dart';
import 'maps_repository.dart';
import 'models.dart';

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

List<String> mapLinksOf(MapDetail map) => [for (final pin in map.pins) ?pin.linkedMapId];

String mapParentsKey(String campaignId) => 'maps.$campaignId.parents';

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

  void pick(String mapId, String? parentId) {
    final next = {...state};
    if (parentId == null) {
      next.remove(mapId);
    } else {
      next[mapId] = parentId;
    }
    state = next;
    ref
        .read(localPreferencesProvider)
        ?.setString(mapParentsKey(campaignId), jsonEncode(next))
        .ignore();
  }
}

final mapParentOverridesProvider =
    NotifierProvider.family<MapParentOverrides, Map<String, String>, String>(
      MapParentOverrides.new,
    );
