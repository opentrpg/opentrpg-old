import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/components.dart' show SectionHeader;
import '../../../core/files/authenticated_image.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/content_widgets.dart';
import '../../../core/ui/markdown_view.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import 'lore_image_dialog.dart';

class LoreEntryBody extends StatelessWidget {
  const LoreEntryBody({
    super.key,
    required this.campaignId,
    required this.entry,
    required this.all,
    required this.isDm,
    required this.onOpenSlug,
  });

  final String campaignId;
  final LoreEntry entry;
  final List<LoreSummary> all;
  final bool isDm;
  final ValueChanged<String> onOpenSlug;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final children = all.where((e) => e.parentId == entry.id).toList();
    final images = entry.attachments.where((a) => a.isImage).toList();
    final others = entry.attachments.where((a) => !a.isImage).toList();
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.only(bottom: 32),
      children: [
        if (entry.cover != null)
          AspectRatio(
            aspectRatio: 16 / 9,
            child: AuthenticatedImage(key: const Key('lore-cover'), url: entry.cover!),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(entry.title, key: const Key('lore-title'), style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Chip(
                    label: Text(entry.category.labelIn(l10n)),
                    visualDensity: VisualDensity.compact,
                  ),
                  if (isDm && entry.visibility.isDmOnly)
                    DmOnlyBadge(key: const Key('lore-dm-badge'), campaignId: campaignId),
                ],
              ),
              const SizedBox(height: 12),
              if (entry.contentMarkdown.trim().isEmpty)
                Text(
                  l10n.loreEntryEmpty,
                  style: theme.textTheme.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                )
              else
                MarkdownView(
                  key: const Key('lore-content'),
                  data: entry.contentMarkdown,
                  titles: {for (final e in all) e.slug: e.title},
                  onLoreLink: onOpenSlug,
                ),
            ],
          ),
        ),
        if (children.isNotEmpty) ...[
          SectionHeader(l10n.loreEntryChildren),
          for (final child in children)
            ListTile(
              key: Key('lore-child-${child.id}'),
              leading: const Icon(Icons.subdirectory_arrow_right),
              title: Text(child.title),
              trailing: isDm && child.visibility.isDmOnly
                  ? DmOnlyBadge(campaignId: campaignId)
                  : null,
              onTap: () => context.push(AppRoutes.loreEntry(campaignId, child.id)),
            ),
        ],
        if (images.isNotEmpty) ...[
          SectionHeader(l10n.loreEntryGallery),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: GridView.count(
              key: const Key('lore-gallery'),
              crossAxisCount: 3,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final image in images)
                  InkWell(
                    key: Key('lore-attachment-${image.id}'),
                    onTap: () => showLoreImage(context, image),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: AuthenticatedImage(url: image.url, compact: true),
                    ),
                  ),
              ],
            ),
          ),
        ],
        if (others.isNotEmpty) ...[
          SectionHeader(l10n.loreEntryFiles),
          for (final file in others)
            ListTile(
              leading: const Icon(Icons.attach_file),
              title: Text(file.caption ?? file.fileName),
            ),
        ],
      ],
    );
  }
}
