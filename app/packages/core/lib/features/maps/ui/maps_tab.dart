import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/files/image_upload.dart';
import '../../../core/files/stored_file.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../data/maps_controllers.dart';
import '../data/models.dart';
import 'map_form_dialog.dart';
import 'map_tile.dart';

export 'map_form_dialog.dart';

class MapsTab extends ConsumerWidget {
  const MapsTab({super.key, required this.campaign});

  final CampaignDetail campaign;

  Future<void> _upload(BuildContext context, WidgetRef ref) async {
    final stored = await pickAndUploadImage(
      context,
      ref,
      kind: FileKind.mapImage,
      campaignId: campaign.id,
      maxWidth: 4096,
      quality: 90,
    );
    if (stored == null || !context.mounted) return;
    final data = await showDialog<MapFormData>(
      context: context,
      builder: (_) => MapFormDialog(
        title: context.l10n.mapsTabNewTitle,
        initialName: stored.fileName.replaceFirst(RegExp(r'\.[^.]*$'), ''),
        gm: ref.readGm(context, campaign.id),
        offerStartCovered: true,
      ),
    );
    if (data == null || !context.mounted) return;
    await runAction(
      context,
      () => ref
          .read(mapsControllerProvider(campaign.id).notifier)
          .create(
            name: data.name,
            fileId: stored.id,
            visibility: data.visibility,
            startCovered: data.startCovered,
          ),
      success: context.l10n.mapsTabCreated,
      describe: describeContentError,
    );
  }

  Future<void> _edit(BuildContext context, WidgetRef ref, MapSummary map) async {
    final data = await showDialog<MapFormData>(
      context: context,
      builder: (_) => MapFormDialog(
        title: context.l10n.mapsTabEditTitle,
        initialName: map.name,
        initialVisibility: map.visibility,
        gm: ref.readGm(context, campaign.id),
      ),
    );
    if (data == null || !context.mounted) return;
    await runAction(
      context,
      () => ref
          .read(mapsControllerProvider(campaign.id).notifier)
          .edit(map.id, name: data.name, visibility: data.visibility),
      success: context.l10n.mapsTabUpdated,
      describe: describeContentError,
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref, MapSummary map) async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l10n.mapsTabDeleteTitle,
      message: l10n.mapsTabDeleteMessage(map.name),
      confirmLabel: l10n.mapsTabDeleteConfirm,
    );
    if (!confirmed || !context.mounted) return;
    await runAction(
      context,
      () => ref.read(mapsControllerProvider(campaign.id).notifier).delete(map.id),
      success: context.l10n.mapsTabDeleted,
      describe: describeContentError,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDm = campaign.myRole.isAtLeastDm;
    final maps = ref.watch(mapsControllerProvider(campaign.id));

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: isDm
          ? OfflineAwareFab(
              fabKey: const Key('maps-new'),
              onPressed: () => _upload(context, ref),
              icon: const Icon(Icons.add_photo_alternate_outlined),
              label: Text(context.l10n.mapsTabUpload),
            )
          : null,
      body: maps.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => ContentErrorView(
          error: error,
          onRetry: () => ref.invalidate(mapsControllerProvider(campaign.id)),
        ),
        data: (list) => RefreshIndicator(
          onRefresh: () => ref.read(mapsControllerProvider(campaign.id).notifier).reload(),
          child: list.isEmpty
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    const SizedBox(height: 96),
                    Center(
                      child: Text(
                        isDm
                            ? context.l10n.mapsTabEmptyDm
                            : context.l10n.mapsTabEmptyPlayer(ref.watchGm(context, campaign.id)),
                        key: const Key('maps-empty'),
                      ),
                    ),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.only(top: 8, bottom: 96),
                  children: [
                    for (final map in list)
                      MapTile(
                        map: map,
                        isDm: isDm,
                        selected: isListDetailSelected(context, map.id),
                        onOpen: () => openListDetail(
                          context,
                          id: map.id,
                          location: AppRoutes.map(campaign.id, map.id),
                        ),
                        onEdit: () => _edit(context, ref, map),
                        onDelete: () => _delete(context, ref, map),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}
