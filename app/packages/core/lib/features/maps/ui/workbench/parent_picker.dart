import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/content/content_visibility.dart';
import '../../../../core/network/api_error.dart';
import '../../../../core/systems/system_terms_ref.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../campaigns/ui/confirm_dialog.dart';
import '../../../campaigns/ui/feedback.dart';
import '../../data/map_tree_controllers.dart';
import '../../data/maps_controllers.dart';
import '../../data/models.dart';
import '../../domain/map_tree.dart';

const _automatic = '\u0000auto';
const _visibility = '\u0000visibility';

Future<void> pickMapParent(
  BuildContext context,
  WidgetRef ref, {
  required String campaignId,
  required String mapId,
  required List<MapSummary> maps,
  required MapTree tree,
}) async {
  final l10n = context.l10n;
  final map = maps.firstWhere((m) => m.id == mapId);
  final hidden = map.visibility.isDmOnly;
  final overrides = ref.read(mapParentOverridesProvider(campaignId));
  final blocked = {mapId, ...tree.descendants(mapId)};
  final byId = {for (final m in maps) m.id: m};
  final current = overrides[mapId] ?? _automatic;
  final picked = await showDialog<String>(
    context: context,
    builder: (context) {
      Widget option(String value, String label, {int depth = 0, Key? key}) => ListTile(
        key: key,
        dense: true,
        selected: value == current,
        contentPadding: EdgeInsetsDirectional.only(start: 16.0 + 16.0 * depth, end: 16),
        leading: Icon(
          value == current ? Icons.radio_button_checked : Icons.radio_button_unchecked,
          size: 20,
        ),
        minLeadingWidth: 20,
        title: Text(label),
        onTap: () => Navigator.of(context).pop(value),
      );
      return SimpleDialog(
        key: const Key('map-parent-dialog'),
        title: Text(l10n.mapsParentTitle(map.name)),
        children: [
          option(_automatic, l10n.mapsParentAuto, key: const Key('map-parent-auto')),
          option('', l10n.mapsParentTop, key: const Key('map-parent-top')),
          const Divider(),
          for (final node in tree.flatten())
            if (!blocked.contains(node.id) && byId[node.id] != null)
              option(
                node.id,
                byId[node.id]!.name,
                depth: node.depth,
                key: Key('map-parent-${node.id}'),
              ),
          const Divider(),
          ListTile(
            key: const Key('map-visibility-toggle'),
            dense: true,
            leading: Icon(
              hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              size: 20,
            ),
            minLeadingWidth: 20,
            title: Text(hidden ? l10n.mapsParentShow : l10n.mapsParentHide),
            subtitle: Text(
              hidden
                  ? l10n.mapsParentNowDmOnly(ref.readGm(context, campaignId))
                  : l10n.mapsParentNowPlayers,
            ),
            onTap: () => Navigator.of(context).pop(_visibility),
          ),
        ],
      );
    },
  );
  if (picked == null || !context.mounted) return;
  if (picked == _visibility) {
    return _toggleVisibility(context, ref, campaignId: campaignId, map: map);
  }
  ref
      .read(mapParentOverridesProvider(campaignId).notifier)
      .pick(mapId, picked == _automatic ? null : picked);
}

Future<void> _toggleVisibility(
  BuildContext context,
  WidgetRef ref, {
  required String campaignId,
  required MapSummary map,
}) async {
  final l10n = context.l10n;
  final hidden = map.visibility.isDmOnly;
  final confirmed = await confirmAction(
    context,
    title: hidden ? l10n.mapsVisibilityShowTitle(map.name) : l10n.mapsVisibilityHideTitle(map.name),
    message: hidden ? l10n.mapsVisibilityShowMessage : l10n.mapsVisibilityHideMessage,
    confirmLabel: hidden ? l10n.mapsVisibilityShowConfirm : l10n.mapsVisibilityHideConfirm,
  );
  if (!confirmed || !context.mounted) return;
  await runAction(
    context,
    () => ref
        .read(mapsControllerProvider(campaignId).notifier)
        .edit(map.id, visibility: hidden ? ContentVisibility.players : ContentVisibility.dmOnly),
    success: hidden
        ? l10n.mapsVisibilityShown(map.name)
        : l10n.mapsVisibilityHidden(map.name, ref.readGm(context, campaignId)),
    describe: describeContentError,
  );
}
