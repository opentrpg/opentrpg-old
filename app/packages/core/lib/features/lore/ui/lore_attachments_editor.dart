import 'package:material_ui/material_ui.dart';

import '../../../core/files/authenticated_image.dart';
import '../../../core/files/stored_file.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class LoreAttachmentsEditor extends StatelessWidget {
  const LoreAttachmentsEditor({
    super.key,
    required this.existing,
    required this.added,
    required this.coverFileId,
    required this.onAdd,
    required this.onRemoveExisting,
    required this.onRemoveAdded,
    required this.onToggleCover,
  });

  final List<LoreAttachment> existing;
  final List<StoredFile> added;
  final String? coverFileId;
  final VoidCallback onAdd;
  final ValueChanged<LoreAttachment> onRemoveExisting;
  final ValueChanged<StoredFile> onRemoveAdded;
  final ValueChanged<String> onToggleCover;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      for (final a in existing)
        LoreAttachmentThumb(
          key: Key('lore-existing-${a.id}'),
          url: a.url,
          isCover: coverFileId == a.fileId,
          onCover: () => onToggleCover(a.fileId),
          onRemove: () => onRemoveExisting(a),
        ),
      for (final f in added)
        LoreAttachmentThumb(
          key: Key('lore-added-${f.id}'),
          url: f.url,
          isCover: coverFileId == f.id,
          onCover: () => onToggleCover(f.id),
          onRemove: () => onRemoveAdded(f),
        ),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(context.l10n.loreEditorImages, style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 4),
        Text(context.l10n.loreEditorCoverHint, style: Theme.of(context).textTheme.bodySmall),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: tiles),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          key: const Key('lore-attach'),
          onPressed: onAdd,
          icon: const Icon(Icons.add_photo_alternate_outlined),
          label: Text(context.l10n.loreEditorAttach),
        ),
      ],
    );
  }
}

class LoreAttachmentThumb extends StatelessWidget {
  const LoreAttachmentThumb({
    super.key,
    required this.url,
    required this.isCover,
    required this.onCover,
    required this.onRemove,
  });

  final String url;
  final bool isCover;
  final VoidCallback onCover;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 96,
      height: 96,
      child: Stack(
        fit: StackFit.expand,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AuthenticatedImage(url: url, compact: true),
          ),
          Positioned(
            left: 0,
            top: 0,
            child: IconButton(
              tooltip: isCover
                  ? context.l10n.loreEditorCoverRemove
                  : context.l10n.loreEditorCoverSet,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(backgroundColor: Colors.black45),
              icon: Icon(isCover ? Icons.star : Icons.star_border, color: Colors.white, size: 20),
              onPressed: onCover,
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: IconButton(
              tooltip: context.l10n.loreEditorImageRemove,
              visualDensity: VisualDensity.compact,
              style: IconButton.styleFrom(backgroundColor: Colors.black45),
              icon: const Icon(Icons.close, color: Colors.white, size: 18),
              onPressed: onRemove,
            ),
          ),
        ],
      ),
    );
  }
}
