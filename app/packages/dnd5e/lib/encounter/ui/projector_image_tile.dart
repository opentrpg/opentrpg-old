import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'projector_image_scene.dart';

class ProjectorImageTile extends StatelessWidget {
  const ProjectorImageTile({
    super.key,
    required this.image,
    required this.live,
    required this.busy,
    required this.onShow,
    required this.onRemove,
  });

  final ProjectorImage image;
  final bool live;
  final bool busy;
  final VoidCallback onShow;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Tooltip(
      message: live ? l.projectorImagesTileHide(image.name) : l.projectorImagesTileShow(image.name),
      child: Material(
        color: tokens.stoneRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: live ? tokens.arcane : tokens.rune, width: live ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onShow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(image.path),
                      fit: BoxFit.cover,
                      cacheWidth: 320,
                      errorBuilder: (_, _, _) =>
                          Center(child: Icon(Icons.broken_image_outlined, color: tokens.boneMuted)),
                    ),
                    if (busy) const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    Positioned(
                      left: 6,
                      bottom: 6,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: (live ? tokens.arcane : tokens.obsidian).withValues(alpha: 0.85),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(6, 3, 8, 3),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                live ? Icons.visibility_off_outlined : Icons.cast,
                                size: 14,
                                color: tokens.bone,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                live ? l.projectorImagesHide : l.projectorImagesShow,
                                style: theme.textTheme.labelSmall?.copyWith(color: tokens.bone),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: IconButton.filledTonal(
                        tooltip: l.projectorImagesRemoveFromList,
                        visualDensity: VisualDensity.compact,
                        iconSize: 16,
                        onPressed: onRemove,
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                child: Text(
                  image.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: live ? tokens.arcaneText : tokens.bone,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
