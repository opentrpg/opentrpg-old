import 'package:material_ui/material_ui.dart';

import '../../../core/theme/components.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/markdown_view.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../lore/data/models.dart';
import '../data/models.dart';

class PinSheet extends StatelessWidget {
  const PinSheet({
    super.key,
    required this.campaignId,
    required this.pin,
    required this.isDm,
    required this.lore,
    required this.onOpenSlug,
    required this.onOpenLore,
    required this.onOpenMap,
    required this.onEdit,
    required this.onDelete,
  });

  final String campaignId;
  final MapPin pin;
  final bool isDm;
  final List<LoreSummary> lore;
  final ValueChanged<String> onOpenSlug;
  final ValueChanged<String> onOpenLore;
  final ValueChanged<String> onOpenMap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final linked = lore.where((e) => e.id == pin.loreEntryId).firstOrNull;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: Column(
          key: const Key('pin-sheet'),
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(pin.icon.icon, color: parsePinColor(pin.color)),
                const SizedBox(width: 8),
                Expanded(child: Text(pin.title, style: theme.textTheme.titleLarge)),
                if (isDm && pin.visibility.isDmOnly) DmOnlyBadge(campaignId: campaignId),
              ],
            ),
            const SizedBox(height: 8),
            if ((pin.note ?? '').trim().isEmpty)
              Text(
                l10n.mapsPinSheetNoNote,
                style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
              )
            else
              MarkdownView(
                data: pin.note!,
                titles: {for (final e in lore) e.slug: e.title},
                onLoreLink: onOpenSlug,
              ),
            if (pin.loreEntryId != null) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('pin-lore-link'),
                onPressed: () => onOpenLore(pin.loreEntryId!),
                icon: const Icon(Icons.menu_book_outlined),
                label: Text(
                  linked == null
                      ? l10n.mapsPinSheetLoreLink
                      : l10n.mapsPinSheetLoreLinkTitled(linked.title),
                ),
              ),
            ],
            if (pin.linkedMapId case final linkedMapId?) ...[
              const SizedBox(height: 8),
              FilledButton.icon(
                key: const Key('pin-open-map'),
                onPressed: () => onOpenMap(linkedMapId),
                icon: const Icon(Icons.map_outlined),
                label: Text(l10n.mapsPinSheetOpenMap),
              ),
            ],
            if (isDm) ...[
              const SizedBox(height: 8),
              _DmActions(onEdit: onEdit, onDelete: onDelete),
            ],
          ],
        ),
      ),
    );
  }
}

class _DmActions extends StatelessWidget {
  const _DmActions({required this.onEdit, required this.onDelete});

  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Row(
      children: [
        OfflineAware(
          builder: (context, canWrite) => FilledButton.tonalIcon(
            key: const Key('pin-edit'),
            style: tonalButtonStyle(context),
            onPressed: !canWrite ? null : onEdit,
            icon: const Icon(Icons.edit_outlined),
            label: Text(l10n.mapsPinSheetEdit),
          ),
        ),
        const SizedBox(width: 8),
        OutlinedButton.icon(
          key: const Key('pin-delete'),
          style: OutlinedButton.styleFrom(foregroundColor: Theme.of(context).colorScheme.error),
          onPressed: onDelete,
          icon: const Icon(Icons.delete_outline),
          label: Text(l10n.mapsPinSheetDelete),
        ),
      ],
    );
  }
}
