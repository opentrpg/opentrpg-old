import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/ui/app_message.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../../lore/data/lore_controllers.dart';
import '../../lore/data/models.dart';
import '../../lore/ui/lore_entry_page.dart' show findLoreBySlug;
import '../data/maps_controllers.dart';
import '../data/models.dart';
import 'pin_form_dialog.dart';
import 'pin_sheet.dart';

class MapPinActions {
  MapPinActions({
    required this.context,
    required this.ref,
    required this.campaignId,
    required this.mapId,
    this.onOpenMap,
  });

  final BuildContext context;
  final WidgetRef ref;
  final String campaignId;
  final String mapId;
  final ValueChanged<String>? onOpenMap;

  MapDetailController get _controller => ref.read(mapDetailControllerProvider(mapId).notifier);

  List<MapSummary> get _linkableMaps => [
    for (final m in ref.read(mapsControllerProvider(campaignId)).value ?? const <MapSummary>[])
      if (m.id != mapId) m,
  ];

  List<LoreSummary> get _lore => ref.read(loreControllerProvider(campaignId)).value ?? const [];

  Future<void> add(double x, double y) async {
    final draft = await showDialog<PinDraft>(
      context: context,
      builder: (_) => PinFormDialog(
        title: context.l10n.mapsPinNewTitle,
        loreEntries: _lore,
        maps: _linkableMaps,
        gm: ref.readGm(context, campaignId),
      ),
    );
    if (draft == null || !context.mounted) return;
    await runAction(
      context,
      () => _controller.addPin(x: x, y: y, draft: draft),
      success: context.l10n.mapsPinAdded,
      describe: describeContentError,
    );
  }

  Future<void> edit(MapPin pin) async {
    final draft = await showDialog<PinDraft>(
      context: context,
      builder: (_) => PinFormDialog(
        title: context.l10n.mapsPinEditTitle,
        initial: PinDraft.of(pin),
        loreEntries: _lore,
        maps: _linkableMaps,
        gm: ref.readGm(context, campaignId),
      ),
    );
    if (draft == null || !context.mounted) return;
    await runAction(
      context,
      () => _controller.editPin(pin.id, draft),
      success: context.l10n.mapsPinUpdated,
      describe: describeContentError,
    );
  }

  Future<void> delete(MapPin pin) async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l10n.mapsPinDeleteTitle,
      message: l10n.mapsPinDeleteMessage(pin.title),
      confirmLabel: l10n.mapsPinDeleteConfirm,
    );
    if (!confirmed || !context.mounted) return;
    await runAction(
      context,
      () => _controller.deletePin(pin.id),
      success: context.l10n.mapsPinDeleted,
      describe: describeContentError,
    );
  }

  Future<void> move(MapPin pin, Offset target) => runAction(
    context,
    () => _controller.movePin(pin.id, x: target.dx, y: target.dy),
    describe: describeContentError,
  );

  void openLore(String entryId) => context.push(AppRoutes.loreEntry(campaignId, entryId));

  void openMap(String id) =>
      onOpenMap != null ? onOpenMap!(id) : context.push(AppRoutes.map(campaignId, id));

  void openSlug(String slug) {
    final target = findLoreBySlug(_lore, slug);
    if (target == null) {
      showAppMessage(context, context.l10n.mapsPinMissingEntry(slug));
      return;
    }
    openLore(target.id);
  }

  void show(MapPin pin, {required bool isDm}) {
    final lore = _lore;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        void closeThen(VoidCallback action) {
          Navigator.of(sheetContext).pop();
          action();
        }

        return PinSheet(
          campaignId: campaignId,
          pin: pin,
          isDm: isDm,
          lore: lore,
          onOpenSlug: (slug) => closeThen(() => openSlug(slug)),
          onOpenLore: (id) => closeThen(() => openLore(id)),
          onOpenMap: (id) => closeThen(() => openMap(id)),
          onEdit: () => closeThen(() => edit(pin)),
          onDelete: () => closeThen(() => delete(pin)),
        );
      },
    );
  }
}
