import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/auth/token_storage.dart';
import '../../../core/files/stored_file.dart';
import '../../../core/server/server_config_controller.dart';
import '../../../core/storage/local_preferences.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../data/library_controllers.dart';
import '../data/library_storage.dart';
import '../data/models.dart';

/// A library PDF: from the device when it has been downloaded, streamed from
/// the server (with the session token) otherwise. It opens on the last page
/// read (kept per document, [libraryPageKey]) and keeps it as the reader
/// turns pages. Used by the reader page and by the floating window of the
/// table.
///
/// Ctrl+F (or the magnifier in the corner) searches the words of the
/// document: without minding capitals or accents, Enter goes to the next
/// match, Shift+Enter to the previous one and Esc closes the search.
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
  PdfViewerController? _ownController;
  // Made when the viewer is ready: the searcher needs the document open.
  PdfTextSearcher? _searcher;
  final _focus = FocusNode(debugLabel: 'library-pdf');
  final _query = TextEditingController();
  final _queryFocus = FocusNode(debugLabel: 'library-pdf-search');
  bool _searching = false;

  PdfViewerController get _controller =>
      widget.controller ?? (_ownController ??= PdfViewerController());

  void _dropSearcher() {
    _searcher
      ?..removeListener(_onSearchChanged)
      ..dispose();
    _searcher = null;
  }

  void _onViewerReady(PdfViewerController controller) {
    _dropSearcher();
    _searcher = PdfTextSearcher(controller)..addListener(_onSearchChanged);
    // What was typed while the document was loading.
    if (_query.text.trim().isNotEmpty) _search(_query.text);
    if (mounted) setState(() {});
  }

  void _onSearchChanged() {
    if (mounted) setState(() {});
  }

  @override
  void didUpdateWidget(LibraryPdfView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.documentId != widget.documentId || oldWidget.controller != widget.controller) {
      _dropSearcher();
      _source = _resolveSource();
      _closeSearch();
    }
  }

  @override
  void dispose() {
    _dropSearcher();
    _focus.dispose();
    _query.dispose();
    _queryFocus.dispose();
    super.dispose();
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

  void _openSearch() {
    setState(() => _searching = true);
    _query.selection = TextSelection(baseOffset: 0, extentOffset: _query.text.length);
    _queryFocus.requestFocus();
  }

  void _closeSearch() {
    if (!_searching && _query.text.isEmpty) return;
    _query.clear();
    _searcher?.resetTextSearch();
    setState(() => _searching = false);
    _focus.requestFocus();
  }

  void _search(String text) {
    final searcher = _searcher;
    final pattern = libraryPdfSearchPattern(text);
    if (pattern == null) {
      searcher?.resetTextSearch();
    } else {
      searcher?.startTextSearch(pattern, caseInsensitive: true);
    }
    setState(() {});
  }

  void _next() {
    final searcher = _searcher;
    if (searcher != null && searcher.hasMatches) searcher.goToNextMatch();
  }

  void _previous() {
    final searcher = _searcher;
    if (searcher != null && searcher.hasMatches) searcher.goToPrevMatch();
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.keyF, control: true): _openSearch,
        const SingleActivator(LogicalKeyboardKey.keyF, meta: true): _openSearch,
      },
      child: Focus(
        focusNode: _focus,
        child: Listener(
          // A click on the page brings the keys here, so Ctrl+F searches the
          // document the reader is looking at.
          onPointerDown: (_) {
            if (!_focus.hasFocus) _focus.requestFocus();
          },
          child: Stack(
            children: [
              Positioned.fill(child: _viewer()),
              Positioned(
                top: 8,
                right: 8,
                child: _searching
                    ? _SearchBar(
                        query: _query,
                        focusNode: _queryFocus,
                        searcher: _searcher,
                        onChanged: _search,
                        onNext: _next,
                        onPrevious: _previous,
                        onClose: _closeSearch,
                      )
                    : _SearchButton(onPressed: _openSearch),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _viewer() {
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
          onViewerReady: (_, controller) {
            _onViewerReady(controller);
            widget.onPageChanged?.call(controller.pageNumber);
          },
          pagePaintCallbacks: [
            (canvas, rect, page) => _searcher?.pageTextMatchPaintCallback(canvas, rect, page),
          ],
        );
        return source.path != null
            ? PdfViewer.file(
                source.path!,
                key: ValueKey(widget.documentId),
                controller: _controller,
                initialPageNumber: _initialPage,
                params: params,
              )
            : PdfViewer.uri(
                source.uri!,
                key: ValueKey(widget.documentId),
                controller: _controller,
                headers: source.headers,
                initialPageNumber: _initialPage,
                params: params,
              );
      },
    );
  }
}

/// The pattern that finds [text] in a PDF without minding capitals or
/// accents ("conjuro" finds "Conjuró"); null when there is nothing to look
/// for. The ñ stays apart from the n, as in Spanish they are different
/// letters.
Pattern? libraryPdfSearchPattern(String text) {
  final words = text.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty);
  if (words.isEmpty) return null;
  const variants = {'a': '[aáàâä]', 'e': '[eéèêë]', 'i': '[iíìîï]', 'o': '[oóòôö]', 'u': '[uúùûü]'};
  const plain = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', //
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
  };
  String word(String w) => w.toLowerCase().split('').map((c) {
    final base = plain[c] ?? c;
    return variants[base] ?? RegExp.escape(c);
  }).join();
  // Words split by a line break in the PDF are still found.
  return RegExp(words.map(word).join(r'\s+'), caseSensitive: false, unicode: true);
}

class _SearchButton extends StatelessWidget {
  const _SearchButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.stoneRaised.withValues(alpha: 0.85),
      shape: CircleBorder(side: BorderSide(color: tokens.rune)),
      child: IconButton(
        key: const Key('library-pdf-search-open'),
        tooltip: 'Buscar en el documento (Ctrl+F)',
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: const Icon(Icons.search, size: 20),
      ),
    );
  }
}

class _SearchBar extends StatelessWidget {
  const _SearchBar({
    required this.query,
    required this.focusNode,
    required this.searcher,
    required this.onChanged,
    required this.onNext,
    required this.onPrevious,
    required this.onClose,
  });

  final TextEditingController query;
  final FocusNode focusNode;

  /// Null while the document is still opening.
  final PdfTextSearcher? searcher;
  final ValueChanged<String> onChanged;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onClose;

  String? get _status {
    if (query.text.trim().isEmpty) return null;
    final searcher = this.searcher;
    if (searcher == null) return 'Abriendo…';
    final count = searcher.matches.length;
    final current = searcher.currentIndex;
    if (count == 0) return searcher.isSearching ? 'Buscando…' : 'Sin resultados';
    final position = current == null ? '–' : '${current + 1}';
    return '$position / $count${searcher.isSearching ? '…' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final status = _status;
    final hasMatches = searcher?.hasMatches ?? false;
    return Material(
      key: const Key('library-pdf-search-bar'),
      color: tokens.stoneRaised,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: tokens.rune),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 10, right: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 180,
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): onClose,
                  const SingleActivator(LogicalKeyboardKey.enter, shift: true): onPrevious,
                  const SingleActivator(LogicalKeyboardKey.arrowUp): onPrevious,
                  const SingleActivator(LogicalKeyboardKey.arrowDown): onNext,
                },
                child: TextField(
                  key: const Key('library-pdf-search-field'),
                  controller: query,
                  focusNode: focusNode,
                  autofocus: true,
                  onChanged: onChanged,
                  onSubmitted: (_) {
                    onNext();
                    focusNode.requestFocus();
                  },
                  textInputAction: TextInputAction.search,
                  style: theme.textTheme.bodyMedium,
                  decoration: const InputDecoration(
                    hintText: 'Buscar en el documento',
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            if (status != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  status,
                  key: const Key('library-pdf-search-status'),
                  style: theme.textTheme.labelMedium
                      ?.merge(AppTypography.numeric)
                      .copyWith(color: tokens.boneMuted),
                ),
              ),
            IconButton(
              key: const Key('library-pdf-search-previous'),
              tooltip: 'Anterior (Shift+Enter)',
              visualDensity: VisualDensity.compact,
              onPressed: hasMatches ? onPrevious : null,
              icon: const Icon(Icons.keyboard_arrow_up),
            ),
            IconButton(
              key: const Key('library-pdf-search-next'),
              tooltip: 'Siguiente (Enter)',
              visualDensity: VisualDensity.compact,
              onPressed: hasMatches ? onNext : null,
              icon: const Icon(Icons.keyboard_arrow_down),
            ),
            IconButton(
              key: const Key('library-pdf-search-close'),
              tooltip: 'Cerrar (Esc)',
              visualDensity: VisualDensity.compact,
              onPressed: onClose,
              icon: const Icon(Icons.close, size: 18),
            ),
          ],
        ),
      ),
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
