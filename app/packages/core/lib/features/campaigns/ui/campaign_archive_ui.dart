import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/files/file_transfer.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';
import '../../../core/ui/app_message.dart';
import '../data/campaign_archive_repository.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_archive.dart';
import '../domain/campaign_models.dart';
import 'campaign_import_preview.dart';

export 'campaign_import_preview.dart';

String describeArchiveError(Object error) {
  final l10n = lookupCoreLocalizations(deviceLocale());
  if (error is DioException) {
    final status = error.response?.statusCode;
    final data = error.response?.data;
    if ((status == 400 || status == 409 || status == 413) &&
        data is Map &&
        data['detail'] is String) {
      return data['detail'] as String;
    }
  }
  return describeApiError(
    error,
    byStatus: {403: l10n.archiveErrorForbidden, 413: l10n.archiveErrorTooLarge},
  );
}

String archiveFileName(String campaignName, DateTime now) {
  final slug = campaignName
      .toLowerCase()
      .replaceAll(RegExp('[\u00e1\u00e0\u00e4]'), 'a')
      .replaceAll(RegExp('[\u00e9\u00e8\u00eb]'), 'e')
      .replaceAll(RegExp('[\u00ed\u00ec\u00ef]'), 'i')
      .replaceAll(RegExp('[\u00f3\u00f2\u00f6]'), 'o')
      .replaceAll(RegExp('[\u00fa\u00f9\u00fc]'), 'u')
      .replaceAll('\u00f1', 'n')
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp('^-+|-+\$'), '');
  final date =
      '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
  return '${slug.isEmpty ? 'campana' : slug}-$date.otrpg';
}

Future<T> _withProgress<T>(
  BuildContext context,
  String title,
  Future<T> Function(TransferProgress onProgress) transfer,
) async {
  final progress = ValueNotifier<double?>(null);
  final navigator = Navigator.of(context, rootNavigator: true);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: true,
    builder: (_) => PopScope(
      canPop: false,
      child: AlertDialog(
        key: const Key('archive-progress'),
        title: Text(title),
        content: ValueListenableBuilder<double?>(
          valueListenable: progress,
          builder: (context, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              LinearProgressIndicator(value: value),
              const SizedBox(height: 8),
              Text(
                value == null
                    ? context.l10n.archiveProgressPreparing
                    : '${(value * 100).round()} %',
              ),
            ],
          ),
        ),
      ),
    ),
  );
  try {
    return await transfer((done, total) {
      progress.value = total > 0 ? (done / total).clamp(0, 1).toDouble() : null;
    });
  } finally {
    navigator.pop();
    progress.dispose();
  }
}

Future<void> exportCampaignArchive(
  BuildContext context,
  WidgetRef ref,
  CampaignDetail campaign,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final saver = ref.read(fileSaverProvider);
  final repository = ref.read(campaignArchiveRepositoryProvider);
  try {
    final bytes = await _withProgress(
      context,
      l10n.archiveExportTitle,
      (onProgress) => repository.export(campaign.id, onProgress: onProgress),
    );
    final saved = await saver(
      fileName: archiveFileName(campaign.name, DateTime.now()),
      bytes: bytes,
      mimeType: 'application/zip',
    );
    if (saved) {
      showAppMessageWith(messenger, l10n.archiveExported(formatArchiveSize(bytes.length)));
    }
  } catch (error) {
    showAppMessageWith(messenger, describeArchiveError(error));
  }
}

Future<void> importCampaignArchive(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.maybeOf(context);
  final l10n = context.l10n;
  final picked = await ref.read(localFilePickerProvider)();
  if (picked == null || !context.mounted) return;
  final repository = ref.read(campaignArchiveRepositoryProvider);
  try {
    final preview = await _withProgress(
      context,
      l10n.archiveReadingTitle,
      (onProgress) => repository.preview(picked.path, onProgress: onProgress),
    );
    if (!context.mounted) return;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => CampaignImportPreviewDialog(preview: preview),
    );
    if (confirmed != true || !context.mounted) return;
    final result = await _withProgress(
      context,
      l10n.archiveImportingTitle,
      (onProgress) => repository.import(
        picked.path,
        allowMissingPacks: preview.missingPacks,
        onProgress: onProgress,
      ),
    );
    ref.invalidate(campaignsControllerProvider);
    showAppMessageWith(messenger, l10n.archiveImported(result.name));
    if (result.unassignedCharacters > 0) {
      await router?.push(AppRoutes.assignCharacters(result.campaignId));
    } else {
      await router?.push(AppRoutes.campaign(result.campaignId));
    }
  } catch (error) {
    showAppMessageWith(messenger, describeArchiveError(error));
  }
}
