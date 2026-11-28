import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/library_controllers.dart';
import '../data/models.dart';
import 'library_pdf_view.dart';

/// Reads a library PDF ([LibraryPdfView]): from the device when it has been
/// downloaded, streamed from the server otherwise, on the last page read.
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
        title: Text(document?.title ?? 'Documento'),
        actions: [
          if (available)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 12),
              child: Tooltip(message: 'Disponible sin conexión', child: Icon(Icons.download_done)),
            ),
        ],
      ),
      body: LibraryPdfView(documentId: documentId),
    );
  }
}
