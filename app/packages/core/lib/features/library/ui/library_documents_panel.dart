import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/empty_state.dart';
import '../../../l10n/core_l10n.dart';
import '../data/library_controllers.dart';
import '../data/models.dart';
import 'library_reader.dart';

class LibraryDocumentsPanel extends ConsumerStatefulWidget {
  const LibraryDocumentsPanel({
    super.key,
    required this.campaignId,
    required this.documentId,
    required this.onOpen,
  });

  final String campaignId;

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
      return LibraryReader(
        key: ValueKey(id),
        documentId: id,
        title: document?.title ?? context.l10n.libraryDocumentDefaultTitle,
        onBack: () => widget.onOpen(null),
      );
    }
    return library.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(libraryControllerProvider),
          child: Text(context.l10n.libraryPanelLoadFailed),
        ),
      ),
      data: (_) {
        if (documents.isEmpty) {
          return EmptyState(
            title: context.l10n.libraryPanelEmptyTitle,
            icon: AppIcons.scroll,
            message: context.l10n.libraryPanelEmptyMessage,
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
                decoration: InputDecoration(
                  hintText: context.l10n.libraryPanelSearchHint,
                  prefixIcon: const Icon(Icons.search),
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
                    _Heading(context.l10n.libraryPanelRecommendedHeading),
                    for (final d in recommended) _tile(d),
                  ],
                  if (others.isNotEmpty) ...[
                    if (recommended.isNotEmpty) _Heading(context.l10n.libraryPanelLibraryHeading),
                    for (final d in others) _tile(d),
                  ],
                  if (matches.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(context.l10n.libraryPanelNoMatches),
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
        [
          d.category.labelIn(context.l10n),
          if (pages != null) context.l10n.libraryPanelPages(pages),
        ].join(' · '),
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
