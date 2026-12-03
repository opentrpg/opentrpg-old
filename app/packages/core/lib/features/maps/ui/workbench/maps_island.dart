import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../l10n/core_l10n.dart';
import '../../data/models.dart';
import '../../domain/map_tree.dart';
import 'maps_list.dart';
import 'table_islands.dart';

class MapsIsland extends StatelessWidget {
  const MapsIsland({
    super.key,
    required this.width,
    required this.listOpen,
    required this.onToggleList,
    required this.current,
    required this.maps,
    required this.tree,
    required this.search,
    required this.currentId,
    required this.onSearch,
    required this.onOpen,
    required this.onBack,
    this.hides = false,
    required this.onPickParent,
  });

  final double width;
  final bool listOpen;
  final VoidCallback onToggleList;
  final MapDetail? current;
  final List<MapSummary> maps;
  final MapTree tree;
  final String search;
  final String currentId;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onOpen;
  final VoidCallback onBack;
  final bool hides;
  final ValueChanged<String>? onPickParent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final byId = {for (final m in maps) m.id: m};
    final path = [for (final id in tree.ancestors(currentId)) ?byId[id]];
    return SizedBox(
      width: width,
      child: TableIsland(
        key: const Key('island-maps'),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                IconButton(
                  key: Key(hides ? 'workbench-maps-hide' : 'workbench-back'),
                  tooltip: hides ? l10n.mapsWorkbenchHidePanel : l10n.mapsWorkbenchBack,
                  onPressed: onBack,
                  icon: hides ? const Icon(Icons.chevron_left) : const BackButtonIcon(),
                ),
                Expanded(
                  child: Text(
                    current?.name ?? l10n.mapsViewerTitle,
                    key: const Key('workbench-map-name'),
                    style: theme.textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                IconButton(
                  key: const Key('workbench-maps-toggle'),
                  tooltip: listOpen ? l10n.mapsWorkbenchHideList : l10n.mapsWorkbenchShowList,
                  onPressed: onToggleList,
                  icon: Icon(listOpen ? Icons.expand_less : Icons.expand_more),
                ),
              ],
            ),
            if (path.isNotEmpty) _MapPath(path: path, current: current, onOpen: onOpen),
            if (listOpen)
              MapsList(
                maps: maps,
                tree: tree,
                search: search,
                currentId: currentId,
                onSearch: onSearch,
                onOpen: onOpen,
                onPickParent: onPickParent,
              ),
          ],
        ),
      ),
    );
  }
}

class _MapPath extends StatelessWidget {
  const _MapPath({required this.path, required this.current, required this.onOpen});

  final List<MapSummary> path;
  final MapDetail? current;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 0, 8, 4),
      child: Wrap(
        key: const Key('workbench-path'),
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          for (final map in path) ...[
            InkWell(
              key: Key('workbench-path-${map.id}'),
              borderRadius: BorderRadius.circular(4),
              onTap: () => onOpen(map.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
                child: Text(
                  map.name,
                  style: theme.textTheme.bodySmall?.copyWith(color: tokens.arcaneText),
                ),
              ),
            ),
            Text(' › ', style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted)),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
            child: Text(
              current?.name ?? '',
              key: const Key('workbench-path-current'),
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
            ),
          ),
        ],
      ),
    );
  }
}
