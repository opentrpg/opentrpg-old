import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../l10n/core_l10n.dart';
import '../../desktop/data/desktop_workspace.dart';
import 'library_pdf_view.dart';

class LibraryReader extends StatefulWidget {
  const LibraryReader({
    super.key,
    required this.documentId,
    required this.title,
    required this.onBack,
  });

  final String documentId;
  final String title;
  final VoidCallback onBack;

  @override
  State<LibraryReader> createState() => LibraryReaderState();
}

class LibraryReaderState extends State<LibraryReader> {
  final _controller = PdfViewerController();
  int? _page;

  int? get _count => _controller.isReady ? _controller.pageCount : null;

  void _go(int page) {
    final count = _count;
    if (count == null) return;
    _controller.goToPage(pageNumber: page.clamp(1, count));
  }

  Future<void> _typePage() async {
    final count = _count;
    if (count == null) return;
    final field = TextEditingController(text: '${_page ?? 1}');
    final page = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.l10n.libraryGoToPage),
        content: TextField(
          key: const Key('documents-window-page-field'),
          controller: field,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(helperText: context.l10n.libraryPageRange(count)),
          onSubmitted: (v) => Navigator.pop(context, int.tryParse(v)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.libraryCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, int.tryParse(field.text)),
            child: Text(context.l10n.libraryGo),
          ),
        ],
      ),
    );
    field.dispose();
    if (page != null) _go(page);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final page = _page;
    final count = _count;
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 480;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 4),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: tokens.rune)),
              ),
              child: Row(
                children: [
                  IconButton(
                    key: const Key('documents-window-back'),
                    tooltip: context.l10n.libraryBackToList,
                    visualDensity: VisualDensity.compact,
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      widget.title,
                      key: const Key('documents-window-title'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall,
                    ),
                  ),
                  IconButton(
                    key: const Key('documents-window-previous'),
                    tooltip: context.l10n.libraryPreviousPage,
                    visualDensity: VisualDensity.compact,
                    onPressed: page != null && page > 1 ? () => _go(page - 1) : null,
                    icon: const Icon(Icons.navigate_before),
                  ),
                  Tooltip(
                    message: context.l10n.libraryJumpToPage,
                    child: InkWell(
                      key: const Key('documents-window-page'),
                      borderRadius: BorderRadius.circular(8),
                      onTap: count == null ? null : _typePage,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
                        child: Text(
                          count == null ? '–' : '${page ?? 1} / $count',
                          style: theme.textTheme.labelLarge?.merge(AppTypography.numeric),
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    key: const Key('documents-window-next'),
                    tooltip: context.l10n.libraryNextPage,
                    visualDensity: VisualDensity.compact,
                    onPressed: page != null && count != null && page < count
                        ? () => _go(page + 1)
                        : null,
                    icon: const Icon(Icons.navigate_next),
                  ),
                  if (wide) ...[
                    IconButton(
                      tooltip: context.l10n.libraryZoomOut,
                      visualDensity: VisualDensity.compact,
                      onPressed: count == null ? null : () => _controller.zoomDown(),
                      icon: const Icon(Icons.zoom_out),
                    ),
                    IconButton(
                      tooltip: context.l10n.libraryZoomIn,
                      visualDensity: VisualDensity.compact,
                      onPressed: count == null ? null : () => _controller.zoomUp(),
                      icon: const Icon(Icons.zoom_in),
                    ),
                  ],
                  IconButton(
                    key: const Key('documents-window-open-tab'),
                    tooltip: context.l10n.libraryOpenInTab,
                    visualDensity: VisualDensity.compact,
                    onPressed: () => openLocation(
                      context,
                      AppRoutes.libraryDocument(widget.documentId),
                      newTab: true,
                    ),
                    icon: const Icon(Icons.open_in_new, size: 20),
                  ),
                ],
              ),
            ),
            Expanded(
              child: LibraryPdfView(
                documentId: widget.documentId,
                controller: _controller,
                onPageChanged: (p) {
                  if (mounted) setState(() => _page = p);
                },
              ),
            ),
          ],
        );
      },
    );
  }
}
