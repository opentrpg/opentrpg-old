import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import 'library_pdf_search.dart';
import 'library_pdf_search_bar.dart';
import 'library_pdf_source.dart';

export 'library_pdf_search.dart';

class LibraryPdfView extends ConsumerStatefulWidget {
  const LibraryPdfView({super.key, required this.documentId, this.controller, this.onPageChanged});

  final String documentId;
  final PdfViewerController? controller;

  final ValueChanged<int?>? onPageChanged;

  @override
  ConsumerState<LibraryPdfView> createState() => _LibraryPdfViewState();
}

class _LibraryPdfViewState extends ConsumerState<LibraryPdfView> {
  late Future<LibraryPdfSource> _source = _resolveSource();
  PdfViewerController? _ownController;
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

  Future<LibraryPdfSource> _resolveSource() => resolveLibraryPdfSource(ref, widget.documentId);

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
                    ? LibraryPdfSearchBar(
                        query: _query,
                        focusNode: _queryFocus,
                        searcher: _searcher,
                        onChanged: _search,
                        onNext: _next,
                        onPrevious: _previous,
                        onClose: _closeSearch,
                      )
                    : LibraryPdfSearchButton(onPressed: _openSearch),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _viewer() {
    return FutureBuilder<LibraryPdfSource>(
      future: _source,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return Center(child: Text(context.l10n.libraryPdfOpenFailed));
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
