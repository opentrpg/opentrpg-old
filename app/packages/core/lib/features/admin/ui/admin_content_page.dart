import '../../../core/systems/system_registry.dart';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_error.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../../l10n/core_l10n.dart';
import '../data/content_packs_controller.dart';
import '../data/content_packs_repository.dart';
import '../domain/content_pack.dart';
import 'content_pack_report_dialog.dart';
import 'content_pack_widgets.dart';
import 'content_upload_progress.dart';

class AdminContentPage extends ConsumerStatefulWidget {
  const AdminContentPage({super.key});

  @override
  ConsumerState<AdminContentPage> createState() => _AdminContentPageState();
}

class _AdminContentPageState extends ConsumerState<AdminContentPage> {
  ContentPacksController get _controller => ref.read(contentPacksControllerProvider.notifier);

  void _showMessage(String message) {
    showAppMessage(context, message);
  }

  Future<void> _import() async {
    final picked = await ref.read(contentPackPickerProvider)();
    if (picked == null || !mounted) return;

    final preview = await runContentUpload(
      context,
      (onProgress) =>
          _controller.preview(filePath: picked.path, fileName: picked.name, onProgress: onProgress),
    );
    if (!mounted) return;
    final report = preview.value;
    if (report == null) return _showFailure(preview.failure!);
    final names = _namesOf(ref.read(contentPacksControllerProvider).value ?? const []);
    if (report.needsReview && !await confirmContentPackReport(context, report, names: names)) {
      return;
    }
    if (!mounted) return;

    final imported = await runContentUpload(
      context,
      (onProgress) => _controller.import(
        filePath: picked.path,
        fileName: picked.name,
        confirm: report.replacesInstalled,
        onProgress: onProgress,
      ),
    );
    if (!mounted) return;
    final result = imported.value;
    if (result == null) return _showFailure(imported.failure!);
    final summary = contentPackCountsSummary(
      result.counts,
      ref.read(defaultGameSystemUiProvider),
      context.l10n,
    );
    _showMessage(
      summary.isEmpty
          ? context.l10n.adminContentImported(result.name)
          : context.l10n.adminContentImportedWithCounts(result.name, summary),
    );
  }

  Future<void> _showFailure(Object failure) async {
    final errors = contentPackErrors(failure);
    if (errors.isNotEmpty) {
      await showDialog<void>(
        context: context,
        builder: (_) => ContentImportErrorsDialog(
          errors: errors,
          detail: errors.length > 1 ? problemDetail(failure) : null,
        ),
      );
    } else {
      _showMessage(
        describeContentError(
          failure,
          byStatus: {
            403: context.l10n.adminContentErrorForbidden,
            413: context.l10n.adminContentErrorTooLarge,
          },
        ),
      );
    }
  }

  Future<void> _delete(ContentPack pack) async {
    final confirmed = await confirmAction(
      context,
      title: context.l10n.adminContentDeleteTitle,
      message: context.l10n.adminContentDeleteMessage(pack.name),
      confirmLabel: context.l10n.adminContentDeleteConfirm,
    );
    if (!confirmed || !mounted) return;
    try {
      await _controller.delete(pack.id);
      if (mounted) _showMessage(context.l10n.adminContentDeleted);
    } catch (error) {
      if (mounted) _showMessage(_deleteError(context, error));
    }
  }

  static Map<String, String> _namesOf(List<ContentPack> packs) => {
    for (final p in packs) p.id: p.name,
  };

  static String _deleteError(BuildContext context, Object error) {
    if (error is DioException && error.response?.statusCode == 409) {
      return switch (problemCode(error)) {
        'base-pack' => context.l10n.adminContentDeleteBasePack,
        _ => problemDetail(error) ?? context.l10n.adminContentDeleteRequired,
      };
    }
    return describeContentError(error, byStatus: {404: context.l10n.adminContentDeleteGone});
  }

  @override
  Widget build(BuildContext context) {
    final packs = ref.watch(contentPacksControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text(context.l10n.adminContentTitle)),
      floatingActionButton: OfflineAwareFab(
        fabKey: const Key('content-import'),
        onPressed: _import,
        icon: const Icon(Icons.upload_file),
        label: Text(context.l10n.adminContentImportButton),
      ),
      body: packs.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(describeApiError(error), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(contentPacksControllerProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(context.l10n.adminContentRetry),
                ),
              ],
            ),
          ),
        ),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  context.l10n.adminContentEmpty(
                    ref.watch(defaultGameSystemUiProvider).builtInSourceLabel,
                  ),
                  key: const Key('content-empty'),
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }
          final names = _namesOf(list);
          return ListView(
            padding: const EdgeInsets.only(bottom: 88),
            children: [
              for (final pack in list) ContentPackTile(pack: pack, onDelete: _delete, names: names),
            ],
          );
        },
      ),
    );
  }
}
