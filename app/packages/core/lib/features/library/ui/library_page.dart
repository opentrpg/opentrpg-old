import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/cache/stale_data.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../data/library_controllers.dart';
import '../data/library_repository.dart';
import '../data/models.dart';
import 'library_document_tile.dart';
import 'library_page_actions.dart';

export 'library_form_dialog.dart';

class LibraryPage extends ConsumerStatefulWidget {
  const LibraryPage({super.key, this.campaignId});

  final String? campaignId;

  @override
  ConsumerState<LibraryPage> createState() => _LibraryPageState();
}

class _LibraryPageState extends ConsumerState<LibraryPage> with LibraryPageActions {
  String _query = '';
  LibraryCategory? _category;
  bool _onlyRecommended = false;

  @override
  Widget build(BuildContext context) {
    final campaignId = widget.campaignId;
    final strings = context.l10n;
    final auth = ref.watch(authControllerProvider);
    final isAdmin = auth is AuthSignedIn && auth.user.isAdmin;
    final isDm =
        campaignId != null &&
        (ref.watch(campaignDetailControllerProvider(campaignId)).value?.myRole.isAtLeastDm ??
            false);
    final library = ref.watch(libraryControllerProvider);
    final downloads = ref.watch(libraryDownloadsProvider);
    final recommended = campaignId == null
        ? null
        : ref.watch(campaignLibraryControllerProvider(campaignId)).value;
    final recommendedIds = {for (final d in recommended ?? const <LibraryDocument>[]) d.id};
    final notes = {for (final d in recommended ?? const <LibraryDocument>[]) d.id: d.note};

    return Scaffold(
      appBar: AppBar(
        title: Text(campaignId == null ? strings.libraryTitle : strings.libraryCampaignTitle),
      ),
      floatingActionButton: isAdmin
          ? OfflineAwareFab(
              fabKey: const Key('library-upload'),
              onPressed: upload,
              icon: const Icon(Icons.upload_file),
              label: Text(strings.libraryUpload),
            )
          : null,
      body: OfflineBannerLayout(
        scopes: [
          staleTree(LibraryRepository.libraryPath),
          if (campaignId != null) staleTree(LibraryRepository.campaignDocumentsPath(campaignId)),
        ],
        child: library.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ContentErrorView(
            error: error,
            onRetry: () => ref.invalidate(libraryControllerProvider),
          ),
          data: (state) {
            var documents = filterLibrary(state.documents, query: _query, category: _category);
            if (state.offline) {
              documents = documents
                  .where((d) => downloads[d.id]?.status == DownloadStatus.available)
                  .toList();
            }
            if (_onlyRecommended) {
              documents = documents.where((d) => recommendedIds.contains(d.id)).toList();
            }
            return RefreshIndicator(
              onRefresh: () => ref.read(libraryControllerProvider.notifier).reload(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 96),
                children: [
                  if (state.offline)
                    MaterialBanner(
                      key: const Key('library-offline'),
                      content: Text(strings.libraryOfflineBanner),
                      actions: const [SizedBox.shrink()],
                    ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                    child: TextField(
                      key: const Key('library-search'),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(Icons.search),
                        hintText: strings.librarySearchHint,
                        border: const OutlineInputBorder(),
                        isDense: true,
                      ),
                      onChanged: (value) => setState(() => _query = value),
                    ),
                  ),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Row(
                      children: [
                        if (campaignId != null)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FilterChip(
                              key: const Key('library-filter-recommended'),
                              avatar: const Icon(Icons.star_outline, size: 18),
                              label: Text(strings.libraryFilterRecommended),
                              selected: _onlyRecommended,
                              onSelected: (v) => setState(() => _onlyRecommended = v),
                            ),
                          ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: ChoiceChip(
                            key: const Key('library-category-all'),
                            label: Text(strings.libraryFilterAll),
                            selected: _category == null,
                            onSelected: (_) => setState(() => _category = null),
                          ),
                        ),
                        for (final c in LibraryCategory.values)
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: ChoiceChip(
                              key: Key('library-category-${c.apiValue}'),
                              label: Text(c.labelIn(strings)),
                              selected: _category == c,
                              onSelected: (_) => setState(() => _category = c),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (documents.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 72),
                      child: Center(
                        child: Text(
                          state.documents.isEmpty
                              ? strings.libraryEmptyLibrary
                              : strings.libraryEmptyFilter,
                          key: const Key('library-empty'),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  for (final document in documents)
                    LibraryDocumentTile(
                      document: document,
                      download: downloads[document.id] ?? DocumentDownload.idle,
                      recommended: recommendedIds.contains(document.id),
                      note: notes[document.id],
                      gm: ref.watchGm(context, campaignId),
                      showRecommend: isDm && !state.offline,
                      canDelete: isAdmin && !document.isSystem && !state.offline,
                      onOpen: () => openDocument(document),
                      onViewInApp: () => context.push(AppRoutes.libraryDocument(document.id)),
                      onDownload: () => downloadDocument(document),
                      onCancel: () =>
                          ref.read(libraryDownloadsProvider.notifier).cancel(document.id),
                      onRemoveDownload: () => removeDownload(document),
                      onToggleRecommended: (value) =>
                          toggleRecommended(campaignId!, document, value),
                      onDelete: () => deleteDocument(document),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
