import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/auth/token_storage.dart';
import '../../../core/files/stored_file.dart';
import '../../../core/server/server_config_controller.dart';
import '../../../core/storage/local_preferences.dart';
import '../data/library_controllers.dart';
import '../data/library_storage.dart';
import '../data/models.dart';

/// A library PDF: from the device when it has been downloaded, streamed from
/// the server (with the session token) otherwise. It opens on the last page
/// read (kept per document, [libraryPageKey]) and keeps it as the reader
/// turns pages. Used by the reader page and by the floating window of the
/// table.
class LibraryPdfView extends ConsumerStatefulWidget {
  const LibraryPdfView({super.key, required this.documentId, this.controller, this.onPageChanged});

  final String documentId;
  final PdfViewerController? controller;

  /// After the page in view changes (and once the document is ready).
  final ValueChanged<int?>? onPageChanged;

  @override
  ConsumerState<LibraryPdfView> createState() => _LibraryPdfViewState();
}

class _LibraryPdfViewState extends ConsumerState<LibraryPdfView> {
  late Future<_PdfSource> _source = _resolveSource();

  @override
  void didUpdateWidget(LibraryPdfView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.documentId != widget.documentId) _source = _resolveSource();
  }

  Future<_PdfSource> _resolveSource() async {
    final storage = ref.read(libraryStorageProvider);
    if (await storage.exists(widget.documentId)) {
      return _PdfSource.local((await storage.fileFor(widget.documentId)).path);
    }
    final document = (await ref.read(libraryControllerProvider.future)).documents
        .where((d) => d.id == widget.documentId)
        .firstOrNull;
    if (document == null) throw StateError('Document not found');
    final token = await ref.read(tokenStorageProvider).readAccessToken();
    final baseUrl = ref.read(serverConfigProvider).baseUrl;
    return _PdfSource.remote(Uri.parse(resolveFileUrl(baseUrl, document.url)), {
      if (token != null) 'Authorization': 'Bearer $token',
    });
  }

  int get _initialPage =>
      ref.read(localPreferencesProvider)?.getInt(libraryPageKey(widget.documentId)) ?? 1;

  void _rememberPage(int? page) {
    if (page != null) {
      ref.read(localPreferencesProvider)?.setInt(libraryPageKey(widget.documentId), page);
    }
    widget.onPageChanged?.call(page);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_PdfSource>(
      future: _source,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text('No se pudo abrir el documento.'));
        }
        final source = snapshot.data;
        if (source == null) return const Center(child: CircularProgressIndicator());
        final params = PdfViewerParams(
          onPageChanged: _rememberPage,
          onViewerReady: (_, controller) => widget.onPageChanged?.call(controller.pageNumber),
        );
        return source.path != null
            ? PdfViewer.file(
                source.path!,
                key: ValueKey(widget.documentId),
                controller: widget.controller,
                initialPageNumber: _initialPage,
                params: params,
              )
            : PdfViewer.uri(
                source.uri!,
                key: ValueKey(widget.documentId),
                controller: widget.controller,
                headers: source.headers,
                initialPageNumber: _initialPage,
                params: params,
              );
      },
    );
  }
}

class _PdfSource {
  _PdfSource.local(String this.path) : uri = null, headers = null;

  _PdfSource.remote(Uri this.uri, Map<String, String> this.headers) : path = null;

  final String? path;
  final Uri? uri;
  final Map<String, String>? headers;
}
