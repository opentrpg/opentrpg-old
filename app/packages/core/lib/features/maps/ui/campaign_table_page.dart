import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/storage/local_preferences.dart';
import '../../../core/theme/icons.dart';
import '../../../core/ui/empty_state.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import '../data/maps_controllers.dart';
import 'workbench/map_workbench.dart';

/// Preference key of the map the table of [campaignId] showed last.
String lastTableMapKey(String campaignId) => 'maps.$campaignId.table';

/// "Mesa": the map table of the DM, straight, without going through the
/// fight: the map it showed last in this campaign (on this device), or the
/// first one. The fight joins from there ("Empezar combate").
class CampaignTablePage extends ConsumerWidget {
  const CampaignTablePage({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final maps = ref.watch(mapsControllerProvider(campaignId));
    return maps.when(
      skipLoadingOnReload: true,
      loading: () => const Scaffold(body: Center(child: CircularProgressIndicator())),
      error: (error, _) => Scaffold(
        body: EmptyState(
          key: const Key('table-maps-error'),
          title: 'No se pudieron cargar los mapas',
          icon: AppIcons.map,
          actions: [
            FilledButton(
              onPressed: () => ref.invalidate(mapsControllerProvider(campaignId)),
              child: const Text('Reintentar'),
            ),
          ],
        ),
      ),
      data: (maps) {
        if (maps.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: const Text('Mesa')),
            body: EmptyState(
              key: const Key('table-no-maps'),
              title: 'Aún no hay mapas',
              icon: AppIcons.map,
              message: 'La mesa muestra un mapa de la campaña y lo lleva a la TV o al proyector. '
                  'Sube uno en Mapas.',
              actions: [
                FilledButton(
                  key: const Key('table-go-maps'),
                  onPressed: () =>
                      context.go(AppRoutes.campaignSection(campaignId, CampaignSection.maps)),
                  child: const Text('Ir a Mapas'),
                ),
              ],
            ),
          );
        }
        final last = ref.read(localPreferencesProvider)?.getString(lastTableMapKey(campaignId));
        final first = ([...maps]..sort((a, b) => a.sortOrder.compareTo(b.sortOrder))).first.id;
        final mapId = maps.any((m) => m.id == last) ? last! : first;
        return MapWorkbench(key: ValueKey(campaignId), campaignId: campaignId, initialMapId: mapId);
      },
    );
  }
}
