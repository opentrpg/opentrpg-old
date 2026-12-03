import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

class ChoiceGrantLine extends StatelessWidget {
  const ChoiceGrantLine({super.key, this.label, this.fixed});

  final String? label;
  final String? fixed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (label != null) Text(label!, style: theme.textTheme.titleSmall),
          if (fixed != null)
            Text(
              fixed!,
              style: theme.textTheme.bodyMedium?.copyWith(color: context.tokens.boneMuted),
            ),
        ],
      ),
    );
  }
}
