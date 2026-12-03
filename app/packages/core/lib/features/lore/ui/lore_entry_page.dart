import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/cache/stale_data.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import '../data/lore_controllers.dart';
import '../data/lore_repository.dart';
import '../data/models.dart';
import 'lore_entry_body.dart';

LoreSummary? findLoreBySlug(List<LoreSummary> entries, String slug) {
  for (final e in entries) {
    if (e.slug == slug) return e;
  }
  final lower = slug.toLowerCase();
  for (final e in entries) {
    if (e.slug.toLowerCase() == lower || e.title.toLowerCase() == lower) return e;
  }
  return null;
}

class LoreEntryPage extends ConsumerWidget {
  const LoreEntryPage({super.key, required this.campaignId, required this.entryId});

  final String campaignId;
  final String entryId;

  Future<void> _delete(BuildContext context, WidgetRef ref, LoreEntry entry) async {
    final l10n = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l10n.loreEntryDeleteTitle,
      message: l10n.loreEntryDeleteMessage(entry.title),
      confirmLabel: l10n.loreEntryDeleteConfirm,
    );
    if (!confirmed || !context.mounted) return;
    final router = GoRouter.of(context);
    final done = await runAction(
      context,
      () => ref.read(loreControllerProvider(campaignId).notifier).delete(entry.id),
      success: context.l10n.loreEntryDeleted,
      describe: describeContentError,
    );
    if (!done) return;
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.campaignSection(campaignId, CampaignSection.lore));
    }
  }

  void _openSlug(BuildContext context, List<LoreSummary> entries, String slug) {
    final target = findLoreBySlug(entries, slug);
    if (target == null) {
      showAppMessage(context, context.l10n.loreEntryMissing(slug));
      return;
    }
    context.push(AppRoutes.loreEntry(campaignId, target.id));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final entry = ref.watch(loreEntryControllerProvider(entryId));
    final role = ref.watch(campaignDetailControllerProvider(campaignId)).value?.myRole;
    final isDm = role?.isAtLeastDm ?? false;
    final all = ref.watch(loreControllerProvider(campaignId)).value ?? const <LoreSummary>[];

    return Scaffold(
      appBar: AppBar(
        title: Text(entry.value?.title ?? l10n.loreEntryTitle),
        actions: [
          if (isDm && entry.value != null) ...[
            OfflineAware(
              builder: (context, canWrite) => IconButton(
                key: const Key('lore-edit'),
                tooltip: l10n.loreEntryEdit,
                icon: const Icon(Icons.edit_outlined),
                onPressed: !canWrite
                    ? null
                    : () => context.push(AppRoutes.loreEdit(campaignId, entryId)),
              ),
            ),
            IconButton(
              key: const Key('lore-delete'),
              tooltip: l10n.loreEntryDelete,
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _delete(context, ref, entry.value!),
            ),
          ],
        ],
      ),
      body: OfflineBannerLayout(
        scopes: [staleTree(LoreRepository.entryPath(entryId))],
        child: entry.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => ContentErrorView(
            error: error,
            onRetry: () => ref.invalidate(loreEntryControllerProvider(entryId)),
          ),
          data: (entry) => LoreEntryBody(
            campaignId: campaignId,
            entry: entry,
            all: all,
            isDm: isDm,
            onOpenSlug: (slug) => _openSlug(context, all, slug),
          ),
        ),
      ),
    );
  }
}
