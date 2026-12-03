import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'projector_image_scene.dart';
import 'projector_image_tile.dart';
import 'projector_images_actions.dart';

export 'projector_image_scene.dart' show ProjectorImage, projectorImagePrefix;

class ProjectorImagesWindow extends ConsumerStatefulWidget {
  const ProjectorImagesWindow({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<ProjectorImagesWindow> createState() => _ProjectorImagesWindowState();
}

class _ProjectorImagesWindowState extends ConsumerState<ProjectorImagesWindow>
    with ProjectorImagesActions<ProjectorImagesWindow> {
  @override
  String get campaignId => widget.campaignId;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final projector = ref.watch(tableProjectorProvider);
    final live = projector.open && !projector.paused ? projector.live?.mapId : null;
    return Column(
      key: const Key('projector-images'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: OutlinedButton.icon(
            key: const Key('projector-images-add'),
            onPressed: add,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: Text(context.l5e.projectorImagesAdd),
          ),
        ),
        Expanded(
          child: images.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      context.l5e.projectorImagesEmpty,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: tokens.boneMuted),
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 160,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: images.length,
                  itemBuilder: (context, i) {
                    final image = images[i];
                    return ProjectorImageTile(
                      key: Key('projector-image-$i'),
                      image: image,
                      live: live == '$projectorImagePrefix${image.path}',
                      busy: showing == image.path,
                      onShow: () => unawaited(show(image)),
                      onRemove: () => remove(image),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
