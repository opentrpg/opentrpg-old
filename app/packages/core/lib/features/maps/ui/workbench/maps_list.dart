import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/content_widgets.dart';
import '../../../../l10n/core_l10n.dart';
import '../../data/models.dart';
import '../../domain/map_tree.dart';

class MapsList extends StatelessWidget {
  const MapsList({
    super.key,
    required this.maps,
    required this.tree,
    required this.search,
    required this.currentId,
    required this.onSearch,
    required this.onOpen,
    required this.onPickParent,
  });

  final List<MapSummary> maps;
  final MapTree tree;
  final String search;
  final String currentId;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onOpen;
  final ValueChanged<String>? onPickParent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final byId = {for (final m in maps) m.id: m};
    final query = search.trim().toLowerCase();
    final rows = query.isEmpty
        ? [
            for (final node in tree.flatten())
              if (byId[node.id] case final map?) (map: map, depth: node.depth),
          ]
        : [
            for (final map in maps)
              if (map.name.toLowerCase().contains(query)) (map: map, depth: 0),
          ];
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
          child: TextField(
            key: const Key('workbench-map-search'),
            onChanged: onSearch,
            decoration: InputDecoration(
              isDense: true,
              hintText: l10n.mapsWorkbenchSearch,
              prefixIcon: const Icon(Icons.search),
              border: const OutlineInputBorder(),
            ),
          ),
        ),
        ConstrainedBox(
          constraints: const BoxConstraints(maxHeight: 320),
          child: ListView(
            shrinkWrap: true,
            padding: EdgeInsets.zero,
            children: [
              for (final row in rows)
                GestureDetector(
                  onSecondaryTap: onPickParent == null ? null : () => onPickParent!(row.map.id),
                  child: ListTile(
                    key: Key('workbench-map-${row.map.id}'),
                    dense: true,
                    selected: row.map.id == currentId,
                    contentPadding: EdgeInsetsDirectional.only(
                      start: 12.0 + 16.0 * row.depth,
                      end: 12,
                    ),
                    leading: row.depth == 0
                        ? null
                        : Icon(Icons.subdirectory_arrow_right, size: 16, color: tokens.boneMuted),
                    minLeadingWidth: 16,
                    horizontalTitleGap: 6,
                    title: Text(row.map.name, maxLines: 1, overflow: TextOverflow.ellipsis),
                    subtitle: query.isEmpty || tree.ancestors(row.map.id).isEmpty
                        ? null
                        : Text(
                            [for (final id in tree.ancestors(row.map.id)) byId[id]?.name ?? '']
                                .join(' › '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                    trailing: row.map.visibility.isDmOnly
                        ? DmOnlyBadge(campaignId: row.map.campaignId)
                        : null,
                    onTap: () => onOpen(row.map.id),
                    onLongPress: onPickParent == null ? null : () => onPickParent!(row.map.id),
                  ),
                ),
              if (rows.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    maps.isEmpty ? l10n.mapsWorkbenchNoMaps : l10n.mapsWorkbenchNoMatch,
                    style: theme.textTheme.bodySmall,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
