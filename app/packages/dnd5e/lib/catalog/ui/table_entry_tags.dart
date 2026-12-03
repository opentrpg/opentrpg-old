import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../characters/domain/format/alignment_format.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../data/models.dart' show BackgroundTableEntry;

String tableEntryTagLabel(Dnd5eLocalizations l, String key, String value) =>
    key == BackgroundTableEntry.alignmentTag ? idealAlignmentLabel(l, value) : value;

class TableEntryTags extends StatelessWidget {
  const TableEntryTags({super.key, required this.tags, this.keyPrefix});

  final Map<String, String> tags;

  final String? keyPrefix;

  @override
  Widget build(BuildContext context) {
    if (tags.isEmpty) return const SizedBox.shrink();
    final l = context.l5e;
    final tokens = context.tokens;
    final style = Theme.of(context).textTheme.labelMedium?.copyWith(color: tokens.boneMuted);
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final tag in tags.entries)
          Container(
            key: keyPrefix == null ? null : Key('$keyPrefix-${tag.key}'),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: tokens.boneMuted.withValues(alpha: 0.6)),
            ),
            child: Text(tableEntryTagLabel(l, tag.key, tag.value), style: style),
          ),
      ],
    );
  }
}
