import 'package:material_ui/material_ui.dart';

import '../../../core/ui/markdown_view.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

class LoreEditorPreview extends StatelessWidget {
  const LoreEditorPreview({
    super.key,
    required this.title,
    required this.content,
    required this.all,
  });

  final TextEditingController title;
  final TextEditingController content;
  final List<LoreSummary> all;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([title, content]),
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            title.text.trim().isEmpty ? context.l10n.loreEditorUntitled : title.text.trim(),
            style: Theme.of(context).textTheme.headlineSmall,
          ),
          const SizedBox(height: 12),
          MarkdownView(
            key: const Key('lore-preview'),
            data: content.text,
            titles: {for (final e in all) e.slug: e.title},
          ),
        ],
      ),
    );
  }
}
