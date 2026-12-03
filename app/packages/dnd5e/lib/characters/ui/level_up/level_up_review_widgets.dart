import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show NameWithOriginal;

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'level_up_widgets.dart';

class LevelUpNewFeatures extends StatelessWidget {
  const LevelUpNewFeatures({super.key, required this.features});

  final List<LevelUpNewFeature> features;

  @override
  Widget build(BuildContext context) {
    if (features.isEmpty) return const SizedBox.shrink();
    final l = context.l5e;
    final theme = Theme.of(context);
    return Column(
      key: const Key('levelup-new-features'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(l.levelUpReviewNewFeatures, style: theme.textTheme.titleMedium),
        ),
        for (final feature in features)
          StyledCard(
            key: Key('levelup-new-feature-${feature.name}'),
            margin: const EdgeInsets.symmetric(vertical: 4),
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                NameWithOriginal(
                  feature.name,
                  original: feature.originalName,
                  style: theme.textTheme.labelLarge,
                ),
                if (feature.description.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  ExpandableText(feature.description),
                ],
              ],
            ),
          ),
      ],
    );
  }
}

class LevelUpReviewRow extends StatelessWidget {
  const LevelUpReviewRow({
    super.key,
    required this.title,
    required this.value,
    required this.onEdit,
    required this.editKey,
    this.error,
  });

  final String title;
  final String value;
  final String? error;
  final VoidCallback? onEdit;
  final Key editKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    return StyledCard(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.fromLTRB(12, 8, 4, 8),
      outline: error == null ? null : tokens.blood,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: theme.textTheme.labelLarge),
                Text(value, style: theme.textTheme.bodyMedium),
                if (error != null)
                  Text(error!, style: theme.textTheme.bodySmall?.copyWith(color: tokens.blood)),
              ],
            ),
          ),
          if (onEdit != null)
            TextButton(key: editKey, onPressed: onEdit, child: Text(context.l5e.levelUpReviewEdit)),
        ],
      ),
    );
  }
}
