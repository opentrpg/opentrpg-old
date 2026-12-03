import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/storage/local_preferences.dart';
import '../../../core/theme/icons.dart';
import '../../../core/ui/empty_state.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import '../data/maps_controllers.dart';
import 'workbench/map_workbench.dart';

String lastTableMapKey(String campaignId) => 'maps.$campaignId.table';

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
          title: context.l10n.mapsTableLoadError,
          icon: AppIcons.map,
          actions: [
            FilledButton(
              onPressed: () => ref.invalidate(mapsControllerProvider(campaignId)),
              child: Text(context.l10n.mapsTableRetry),
            ),
          ],
        ),
      ),
      data: (maps) {
        if (maps.isEmpty) {
          return Scaffold(
            appBar: AppBar(title: Text(context.l10n.mapsTableTitle)),
            body: EmptyState(
              key: const Key('table-no-maps'),
              title: context.l10n.mapsTableNoMaps,
              icon: AppIcons.map,
              message: context.l10n.mapsTableNoMapsMessage,
              actions: [
                FilledButton(
                  key: const Key('table-go-maps'),
                  onPressed: () =>
                      context.go(AppRoutes.campaignSection(campaignId, CampaignSection.maps)),
                  child: Text(context.l10n.mapsTableGoMaps),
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
