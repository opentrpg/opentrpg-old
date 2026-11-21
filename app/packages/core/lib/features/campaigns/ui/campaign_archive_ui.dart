import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/files/file_transfer.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/app_message.dart';
import '../data/campaign_archive_repository.dart';
import '../data/campaigns_controller.dart';
import '../domain/campaign_archive.dart';
import '../domain/campaign_models.dart';

/// Message of a failed export or import: the reason the server gives for a
/// rejected archive (it says what is wrong with it), or the usual texts.
String describeArchiveError(Object error) {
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
    byStatus: const {
      403: 'Solo el propietario de la campaña o un administrador pueden exportarla.',
      413: 'El archivo es demasiado grande para este servidor.',
    },
  );
}

/// "campana-de-ejemplo-20261121.otrpg" from the name of the campaign.
String archiveFileName(String campaignName, DateTime now) {
  final slug = campaignName
      .toLowerCase()
      .replaceAll(RegExp('[áàä]'), 'a')
      .replaceAll(RegExp('[éèë]'), 'e')
      .replaceAll(RegExp('[íìï]'), 'i')
      .replaceAll(RegExp('[óòö]'), 'o')
      .replaceAll(RegExp('[úùü]'), 'u')
      .replaceAll('ñ', 'n')
      .replaceAll(RegExp('[^a-z0-9]+'), '-')
      .replaceAll(RegExp('^-+|-+\$'), '');
  final date =
      '${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}';
  return '${slug.isEmpty ? 'campana' : slug}-$date.otrpg';
}

/// Runs [transfer] behind a dialog with its progress ([title] and a bar that
/// follows the bytes sent or received). The dialog closes when it ends.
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
              Text(value == null ? 'Preparando…' : '${(value * 100).round()} %'),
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

/// "Exportar campaña": downloads the `.otrpg` archive with its progress and
/// lets the user keep it or share it.
Future<void> exportCampaignArchive(
  BuildContext context,
  WidgetRef ref,
  CampaignDetail campaign,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final saver = ref.read(fileSaverProvider);
  final repository = ref.read(campaignArchiveRepositoryProvider);
  try {
    final bytes = await _withProgress(
      context,
      'Exportando la campaña',
      (onProgress) => repository.export(campaign.id, onProgress: onProgress),
    );
    final saved = await saver(
      fileName: archiveFileName(campaign.name, DateTime.now()),
      bytes: bytes,
      mimeType: 'application/zip',
    );
    if (saved) {
      showAppMessageWith(messenger, 'Campaña exportada (${formatArchiveSize(bytes.length)}).');
    }
  } catch (error) {
    showAppMessageWith(messenger, describeArchiveError(error));
  }
}

/// "Importar campaña": picks a `.otrpg` file, shows what it carries, imports
/// it as a new campaign of the user once confirmed and opens it on "Asignar
/// personajes" when it has characters to assign.
Future<void> importCampaignArchive(BuildContext context, WidgetRef ref) async {
  final messenger = ScaffoldMessenger.of(context);
  final router = GoRouter.maybeOf(context);
  final picked = await ref.read(localFilePickerProvider)();
  if (picked == null || !context.mounted) return;
  final repository = ref.read(campaignArchiveRepositoryProvider);
  try {
    final preview = await _withProgress(
      context,
      'Leyendo el archivo',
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
      'Importando la campaña',
      (onProgress) => repository.import(
        picked.path,
        allowMissingPacks: preview.missingPacks,
        onProgress: onProgress,
      ),
    );
    ref.invalidate(campaignsControllerProvider);
    showAppMessageWith(messenger, 'Campaña «${result.name}» importada.');
    if (result.unassignedCharacters > 0) {
      await router?.push(AppRoutes.assignCharacters(result.campaignId));
    } else {
      await router?.push(AppRoutes.campaign(result.campaignId));
    }
  } catch (error) {
    showAppMessageWith(messenger, describeArchiveError(error));
  }
}

/// Preview of an archive before importing it: name, system, what it carries,
/// the content packs this server lacks (in gold) and the warnings. Pops true
/// to import.
class CampaignImportPreviewDialog extends StatelessWidget {
  const CampaignImportPreviewDialog({super.key, required this.preview});

  final CampaignArchivePreview preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final counts = [
      for (final MapEntry(:key, value: label) in archiveCountLabels.entries)
        if ((preview.counts[key] ?? 0) > 0) (label, preview.counts[key]!),
    ];
    final muted = theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted);
    return AlertDialog(
      key: const Key('campaign-import-preview'),
      title: Text('Importar «${preview.name}»'),
      content: SizedBox(
        width: double.maxFinite,
        child: ListView(
          shrinkWrap: true,
          children: [
            Text(
              '${preview.systemName.isEmpty ? preview.systemId : preview.systemName} · '
              '${formatArchiveSize(preview.sizeBytes)}',
              style: muted,
            ),
            const SizedBox(height: 8),
            const Text(
              'Se crea una campaña nueva y tú quedas como propietario. Los usuarios no viajan: '
              'después asignas cada personaje a un miembro.',
            ),
            const SizedBox(height: 12),
            Text('Contenido', style: theme.textTheme.titleSmall),
            for (final (label, count) in counts)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(label)),
                    Text('$count', key: Key('archive-count-$label')),
                  ],
                ),
              ),
            if (preview.unassignedCharacters > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  preview.unassignedCharacters == 1
                      ? '1 personaje quedará sin asignar.'
                      : '${preview.unassignedCharacters} personajes quedarán sin asignar.',
                  style: muted,
                ),
              ),
            if (preview.contentPacks.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text('Paquetes de contenido', style: theme.textTheme.titleSmall),
              for (final pack in preview.contentPacks) _PackLine(pack: pack),
            ],
            if (preview.missingPacks)
              Container(
                key: const Key('archive-missing-packs'),
                margin: const EdgeInsets.only(top: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: tokens.arcane.withValues(alpha: 0.14),
                  border: Border.all(color: tokens.arcane),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Este servidor no tiene todos los paquetes de contenido de la campaña. Puedes '
                  'importarla igualmente: lo que dependa de ellos aparecerá para sustituirlo.',
                ),
              ),
            for (final warning in preview.warnings)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(warning, style: muted),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          key: const Key('campaign-import-confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(preview.missingPacks ? 'Importar sin esos paquetes' : 'Importar'),
        ),
      ],
    );
  }
}

class _PackLine extends StatelessWidget {
  const _PackLine({required this.pack});

  final ArchivePackStatus pack;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final (color, note) = switch (pack.state) {
      ArchivePackState.ok => (tokens.moss, 'Instalado'),
      ArchivePackState.missing => (tokens.arcaneText, 'Falta en este servidor'),
      ArchivePackState.version => (
        tokens.arcaneText,
        'Aquí tienes la versión ${pack.installedVersion}',
      ),
    };
    return Padding(
      key: Key('archive-pack-${pack.id}'),
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          Icon(
            pack.state == ArchivePackState.ok ? Icons.check_circle_outline : Icons.error_outline,
            size: 18,
            color: color,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text('${pack.name} ${pack.version}')),
          Text(note, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: color)),
        ],
      ),
    );
  }
}
