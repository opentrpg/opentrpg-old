import 'package:material_ui/material_ui.dart';

import '../../../core/files/stored_file.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class LibraryDocumentTile extends StatelessWidget {
  const LibraryDocumentTile({
    super.key,
    required this.document,
    required this.download,
    required this.recommended,
    required this.note,
    required this.gm,
    required this.showRecommend,
    required this.canDelete,
    required this.onOpen,
    required this.onViewInApp,
    required this.onDownload,
    required this.onCancel,
    required this.onRemoveDownload,
    required this.onToggleRecommended,
    required this.onDelete,
  });

  final LibraryDocument document;
  final DocumentDownload download;
  final bool recommended;
  final String? note;
  final String gm;
  final bool showRecommend;
  final bool canDelete;
  final VoidCallback onOpen;
  final VoidCallback onViewInApp;
  final VoidCallback onDownload;
  final VoidCallback onCancel;
  final VoidCallback onRemoveDownload;
  final ValueChanged<bool> onToggleRecommended;
  final VoidCallback onDelete;

  String _details(CoreLocalizations strings) => [
    document.category.labelIn(strings),
    if (document.pageCount != null) strings.libraryPagesShort(document.pageCount!),
    if (document.sizeBytes > 0) formatFileSize(document.sizeBytes),
  ].join(' · ');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final strings = context.l10n;
    final id = document.id;
    final status = switch (download.status) {
      DownloadStatus.idle => strings.libraryStatusIdle,
      DownloadStatus.downloading => strings.libraryStatusDownloading,
      DownloadStatus.available => strings.libraryStatusAvailable,
    };
    return ListTile(
      key: Key('library-doc-$id'),
      isThreeLine: true,
      leading: const CircleAvatar(child: Icon(Icons.picture_as_pdf_outlined)),
      title: Text(document.title),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(_details(strings)),
          if (note != null && recommended)
            Text(strings.libraryDmNote(note!, gm), style: theme.textTheme.bodySmall),
          Text(
            status,
            key: Key('library-status-$id'),
            style: theme.textTheme.bodySmall?.copyWith(
              color: download.status == DownloadStatus.available ? theme.colorScheme.primary : null,
            ),
          ),
        ],
      ),
      onTap: onOpen,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showRecommend)
            IconButton(
              key: Key('library-recommend-$id'),
              tooltip: recommended
                  ? strings.libraryRemoveRecommended
                  : strings.libraryRecommendInCampaign,
              icon: Icon(recommended ? Icons.star : Icons.star_border),
              onPressed: () => onToggleRecommended(!recommended),
            )
          else if (recommended)
            Icon(Icons.star, color: theme.colorScheme.primary, size: 20),
          switch (download.status) {
            DownloadStatus.idle => IconButton(
              key: Key('library-download-$id'),
              tooltip: strings.libraryDownload,
              icon: const Icon(Icons.download_outlined),
              onPressed: onDownload,
            ),
            DownloadStatus.downloading => IconButton(
              key: Key('library-progress-$id'),
              tooltip: strings.libraryCancelDownload,
              onPressed: onCancel,
              icon: Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(value: download.progress, strokeWidth: 2.5),
                  ),
                  const Icon(Icons.close, size: 14),
                ],
              ),
            ),
            DownloadStatus.available => IconButton(
              key: Key('library-remove-$id'),
              tooltip: strings.libraryRemoveDownload,
              icon: const Icon(Icons.download_done),
              onPressed: onRemoveDownload,
            ),
          },
          PopupMenuButton<String>(
            key: Key('library-menu-$id'),
            onSelected: (value) => value == 'delete' ? onDelete() : onViewInApp(),
            itemBuilder: (_) => [
              PopupMenuItem(
                key: Key('library-view-$id'),
                value: 'view',
                child: Text(strings.libraryViewInApp),
              ),
              if (canDelete) PopupMenuItem(value: 'delete', child: Text(strings.libraryDelete)),
            ],
          ),
        ],
      ),
    );
  }
}
