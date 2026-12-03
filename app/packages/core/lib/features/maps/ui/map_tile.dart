import 'package:material_ui/material_ui.dart';

import '../../../core/files/authenticated_image.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

enum MapAction { edit, delete }

class MapTile extends StatelessWidget {
  const MapTile({
    super.key,
    required this.map,
    required this.isDm,
    this.selected = false,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final MapSummary map;
  final bool isDm;

  final bool selected;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      key: Key('map-${map.id}'),
      clipBehavior: Clip.antiAlias,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: Theme.of(context).colorScheme.primary, width: 2),
            )
          : null,
      child: InkWell(
        onTap: onOpen,
        child: Row(
          children: [
            SizedBox(width: 96, height: 72, child: AuthenticatedImage(url: map.url, compact: true)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    map.name,
                    style: Theme.of(context).textTheme.titleMedium,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (isDm && map.visibility.isDmOnly)
                    Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: DmOnlyBadge(campaignId: map.campaignId),
                      ),
                    ),
                ],
              ),
            ),
            if (isDm)
              PopupMenuButton<MapAction>(
                key: Key('map-menu-${map.id}'),
                onSelected: (action) => switch (action) {
                  MapAction.edit => onEdit(),
                  MapAction.delete => onDelete(),
                },
                itemBuilder: (_) => [
                  PopupMenuItem(value: MapAction.edit, child: Text(context.l10n.mapsTabMenuEdit)),
                  PopupMenuItem(
                    value: MapAction.delete,
                    child: Text(context.l10n.mapsTabMenuDelete),
                  ),
                ],
              )
            else
              const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
