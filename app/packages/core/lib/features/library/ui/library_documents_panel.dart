import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../core/ui/empty_state.dart';
import '../../desktop/data/desktop_workspace.dart';
import '../data/library_controllers.dart';
import '../data/models.dart';
import 'library_pdf_view.dart';

/// "Documentos" of the table: the PDFs uploaded to the library (the ones the
/// DM recommends for [campaignId] first) and, once one is chosen, the PDF
/// itself with a bar to move through it: back to the list, previous and next
/// page, the page number (typed to jump), zoom and "open in a tab". The page
/// that owns the panel keeps which document is open ([documentId],
/// [onOpen]), so closing and opening the window comes back to it.
class LibraryDocumentsPanel extends ConsumerStatefulWidget {
  const LibraryDocumentsPanel({
    super.key,
    required this.campaignId,
    required this.documentId,
    required this.onOpen,
  });

  final String campaignId;

  /// The document open, or null for the list.
  final String? documentId;
  final ValueChanged<String?> onOpen;

  @override
  ConsumerState<LibraryDocumentsPanel> createState() => _LibraryDocumentsPanelState();
}

class _LibraryDocumentsPanelState extends ConsumerState<LibraryDocumentsPanel> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final id = widget.documentId;
    final library = ref.watch(libraryControllerProvider);
    final documents = library.value?.documents ?? const <LibraryDocument>[];
    if (id != null) {
      final document = documents.where((d) => d.id == id).firstOrNull;
      return _Reader(
        key: ValueKey(id),
        documentId: id,
        title: document?.title ?? 'Documento',
        onBack: () => widget.onOpen(null),
      );
    }
    return library.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(libraryControllerProvider),
          child: const Text('No se pudo cargar. Reintentar'),
        ),
      ),
      data: (_) {
        if (documents.isEmpty) {
          return const EmptyState(
            title: 'Sin documentos',
            icon: AppIcons.scroll,
            message: 'Sube PDF a la biblioteca para leerlos desde la mesa.',
          );
        }
        final recommendedIds = {
          for (final d
              in ref.watch(campaignLibraryControllerProvider(widget.campaignId)).value ??
                  const <LibraryDocument>[])
            d.id,
        };
        final matches = filterLibrary(documents, query: _query);
        final recommended = [
          for (final d in matches)
            if (recommendedIds.contains(d.id)) d,
        ];
        final others = [
          for (final d in matches)
            if (!recommendedIds.contains(d.id)) d,
        ];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 4),
              child: TextField(
                key: const Key('documents-window-search'),
                decoration: const InputDecoration(
                  hintText: 'Buscar documento',
                  prefixIcon: Icon(Icons.search),
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            Expanded(
              child: ListView(
                key: const Key('documents-window-list'),
                padding: const EdgeInsets.only(bottom: 12),
                children: [
                  if (recommended.isNotEmpty) ...[
                    const _Heading('Recomendados para la campaña'),
                    for (final d in recommended) _tile(d),
                  ],
                  if (others.isNotEmpty) ...[
                    if (recommended.isNotEmpty) const _Heading('Biblioteca'),
                    for (final d in others) _tile(d),
                  ],
                  if (matches.isEmpty)
                    const Padding(
                      padding: EdgeInsets.all(16),
                      child: Text('Ningún documento coincide con la búsqueda.'),
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _tile(LibraryDocument d) {
    final pages = d.pageCount;
    return ListTile(
      key: Key('documents-window-${d.id}'),
      dense: true,
      leading: AppIcon(AppIcons.scroll, size: 20, color: context.tokens.boneMuted),
      title: Text(d.title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(
        [d.category.label, if (pages != null) '$pages páginas'].join(' · '),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      onTap: () => widget.onOpen(d.id),
    );
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.title);

  final String title;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
    child: Text(
      title,
      style: Theme.of(context).textTheme.labelLarge?.copyWith(color: context.tokens.boneMuted),
    ),
  );
}

/// The open PDF with its bar.
class _Reader extends StatefulWidget {
  const _Reader({super.key, required this.documentId, required this.title, required this.onBack});

  final String documentId;
  final String title;
  final VoidCallback onBack;

  @override
  State<_Reader> createState() => _ReaderState();
}

class _ReaderState extends State<_Reader> {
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
        title: const Text('Ir a la página'),
        content: TextField(
          key: const Key('documents-window-page-field'),
          controller: field,
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          decoration: InputDecoration(helperText: 'De 1 a $count'),
          onSubmitted: (v) => Navigator.pop(context, int.tryParse(v)),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
            onPressed: () => Navigator.pop(context, int.tryParse(field.text)),
            child: const Text('Ir'),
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
        // Narrow, the zoom stays on the wheel of the mouse and the pinch.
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
                    tooltip: 'Volver a la lista',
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
                    tooltip: 'Página anterior',
                    visualDensity: VisualDensity.compact,
                    onPressed: page != null && page > 1 ? () => _go(page - 1) : null,
                    icon: const Icon(Icons.navigate_before),
                  ),
                  Tooltip(
                    message: 'Ir a una página',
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
                    tooltip: 'Página siguiente',
                    visualDensity: VisualDensity.compact,
                    onPressed: page != null && count != null && page < count
                        ? () => _go(page + 1)
                        : null,
                    icon: const Icon(Icons.navigate_next),
                  ),
                  if (wide) ...[
                    IconButton(
                      tooltip: 'Alejar',
                      visualDensity: VisualDensity.compact,
                      onPressed: count == null ? null : () => _controller.zoomDown(),
                      icon: const Icon(Icons.zoom_out),
                    ),
                    IconButton(
                      tooltip: 'Acercar',
                      visualDensity: VisualDensity.compact,
                      onPressed: count == null ? null : () => _controller.zoomUp(),
                      icon: const Icon(Icons.zoom_in),
                    ),
                  ],
                  IconButton(
                    key: const Key('documents-window-open-tab'),
                    tooltip: 'Abrir en una pestaña',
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
