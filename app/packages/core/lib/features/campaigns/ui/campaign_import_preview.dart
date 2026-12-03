import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../domain/campaign_archive.dart';

class CampaignImportPreviewDialog extends StatelessWidget {
  const CampaignImportPreviewDialog({super.key, required this.preview});

  final CampaignArchivePreview preview;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    final counts = [
      for (final key in archiveCountKeys)
        if ((preview.counts[key] ?? 0) > 0) (key, archiveCountLabel(l10n, key)!, preview.counts[key]!),
    ];
    final muted = theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted);
    return AlertDialog(
      key: const Key('campaign-import-preview'),
      title: Text(l10n.archivePreviewTitle(preview.name)),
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
            Text(l10n.archivePreviewIntro),
            const SizedBox(height: 12),
            Text(l10n.archivePreviewContent, style: theme.textTheme.titleSmall),
            for (final (key, label, count) in counts)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Row(
                  children: [
                    Expanded(child: Text(label)),
                    Text('$count', key: Key('archive-count-$key')),
                  ],
                ),
              ),
            if (preview.unassignedCharacters > 0)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  l10n.archivePreviewUnassigned(preview.unassignedCharacters),
                  style: muted,
                ),
              ),
            if (preview.contentPacks.isNotEmpty) ...[
              const SizedBox(height: 12),
              Text(l10n.archivePreviewPacks, style: theme.textTheme.titleSmall),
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
                child: Text(l10n.archivePreviewMissingPacks),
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
          child: Text(l10n.archivePreviewCancel),
        ),
        FilledButton(
          key: const Key('campaign-import-confirm'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(
            preview.missingPacks
                ? l10n.archivePreviewImportWithoutPacks
                : l10n.archivePreviewImport,
          ),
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
    final l10n = context.l10n;
    final (color, note) = switch (pack.state) {
      ArchivePackState.ok => (tokens.moss, l10n.archivePackInstalled),
      ArchivePackState.missing => (tokens.arcaneText, l10n.archivePackMissing),
      ArchivePackState.version => (
        tokens.arcaneText,
        l10n.archivePackVersion('${pack.installedVersion}'),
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
