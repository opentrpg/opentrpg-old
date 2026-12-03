import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/core_l10n.dart';
import '../data/library_controllers.dart';
import '../data/models.dart';
import 'library_pdf_view.dart';

class PdfViewerPage extends ConsumerWidget {
  const PdfViewerPage({super.key, required this.documentId});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final document = ref
        .watch(libraryControllerProvider)
        .value
        ?.documents
        .where((d) => d.id == documentId)
        .firstOrNull;
    final available =
        ref.watch(libraryDownloadsProvider)[documentId]?.status == DownloadStatus.available;

    return Scaffold(
      appBar: AppBar(
        title: Text(document?.title ?? context.l10n.libraryDocumentDefaultTitle),
        actions: [
          if (available)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Tooltip(
                message: context.l10n.libraryStatusAvailable,
                child: const Icon(Icons.download_done),
              ),
            ),
        ],
      ),
      body: LibraryPdfView(documentId: documentId),
    );
  }
}
