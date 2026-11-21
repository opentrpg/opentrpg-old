import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/components.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/markdown_view.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../../lore/data/lore_controllers.dart';
import '../../lore/data/models.dart';
import '../../lore/ui/lore_entry_page.dart' show findLoreBySlug;
import '../data/maps_controllers.dart';
import '../data/models.dart';
import 'pin_form_dialog.dart';

/// What can be done with the pins of the map [mapId] from [context]: add,
/// edit, move and delete them (DMs) and the sheet a tap opens, with its note,
/// lore link and the map it leads to. The phone viewer and the desktop map
/// table use the same actions.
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

  /// Opens the map a pin leads to; by default its page is pushed.
  final ValueChanged<String>? onOpenMap;

  MapDetailController get _controller => ref.read(mapDetailControllerProvider(mapId).notifier);

  /// Other maps of the campaign a pin can lead to.
  List<MapSummary> get _linkableMaps => [
    for (final m in ref.read(mapsControllerProvider(campaignId)).value ?? const <MapSummary>[])
      if (m.id != mapId) m,
  ];

  List<LoreSummary> get _lore => ref.read(loreControllerProvider(campaignId)).value ?? const [];

  Future<void> add(double x, double y) async {
    final draft = await showDialog<PinDraft>(
      context: context,
      builder: (_) => PinFormDialog(title: 'Nuevo pin', loreEntries: _lore, maps: _linkableMaps),
    );
    if (draft == null || !context.mounted) return;
    await runAction(
      context,
      () => _controller.addPin(x: x, y: y, draft: draft),
      success: 'Pin añadido.',
      describe: describeContentError,
    );
  }

  Future<void> edit(MapPin pin) async {
    final draft = await showDialog<PinDraft>(
      context: context,
      builder: (_) => PinFormDialog(
        title: 'Editar pin',
        initial: PinDraft.of(pin),
        loreEntries: _lore,
        maps: _linkableMaps,
      ),
    );
    if (draft == null || !context.mounted) return;
    await runAction(
      context,
      () => _controller.editPin(pin.id, draft),
      success: 'Pin actualizado.',
      describe: describeContentError,
    );
  }

  Future<void> delete(MapPin pin) async {
    final confirmed = await confirmAction(
      context,
      title: 'Eliminar pin',
      message: '¿Seguro que quieres eliminar "${pin.title}"?',
      confirmLabel: 'Eliminar',
    );
    if (!confirmed || !context.mounted) return;
    await runAction(
      context,
      () => _controller.deletePin(pin.id),
      success: 'Pin eliminado.',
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
      showAppMessage(context, 'No existe la entrada "$slug".');
      return;
    }
    openLore(target.id);
  }

  /// The sheet of [pin]: its note, its lore entry, the map it leads to and,
  /// for DMs, "Editar" and "Eliminar".
  void show(MapPin pin, {required bool isDm}) {
    final lore = _lore;
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        void closeThen(VoidCallback action) {
          Navigator.of(sheetContext).pop();
          action();
        }

        final linked = lore.where((e) => e.id == pin.loreEntryId).firstOrNull;
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              key: const Key('pin-sheet'),
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(pin.icon.icon, color: parsePinColor(pin.color)),
                    const SizedBox(width: 8),
                    Expanded(child: Text(pin.title, style: theme.textTheme.titleLarge)),
                    if (isDm && pin.visibility.isDmOnly) const DmOnlyBadge(),
                  ],
                ),
                const SizedBox(height: 8),
                if ((pin.note ?? '').trim().isEmpty)
                  Text(
                    'Sin nota.',
                    style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                  )
                else
                  MarkdownView(
                    data: pin.note!,
                    titles: {for (final e in lore) e.slug: e.title},
                    onLoreLink: (slug) => closeThen(() => openSlug(slug)),
                  ),
                if (pin.loreEntryId != null) ...[
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    key: const Key('pin-lore-link'),
                    onPressed: () => closeThen(() => openLore(pin.loreEntryId!)),
                    icon: const Icon(Icons.menu_book_outlined),
                    label: Text(linked == null ? 'Ver entrada de lore' : 'Ver "${linked.title}"'),
                  ),
                ],
                if (pin.linkedMapId case final linkedMapId?) ...[
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const Key('pin-open-map'),
                    onPressed: () => closeThen(() => openMap(linkedMapId)),
                    icon: const Icon(Icons.map_outlined),
                    label: const Text('Abrir mapa'),
                  ),
                ],
                if (isDm) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      OfflineAware(
                        builder: (context, canWrite) => FilledButton.tonalIcon(
                          key: const Key('pin-edit'),
                          style: tonalButtonStyle(context),
                          onPressed: !canWrite ? null : () => closeThen(() => edit(pin)),
                          icon: const Icon(Icons.edit_outlined),
                          label: const Text('Editar'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      OutlinedButton.icon(
                        key: const Key('pin-delete'),
                        style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error),
                        onPressed: () => closeThen(() => delete(pin)),
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Eliminar'),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
