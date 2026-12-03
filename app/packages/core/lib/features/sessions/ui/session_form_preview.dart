import 'package:material_ui/material_ui.dart';

import '../../../core/ui/markdown_view.dart';
import '../../../l10n/core_l10n.dart';
import '../domain/sessions_format.dart';

class SessionFormPreview extends StatelessWidget {
  const SessionFormPreview({
    super.key,
    required this.title,
    required this.notes,
    required this.wallClock,
  });

  final TextEditingController title;
  final TextEditingController notes;
  final DateTime? wallClock;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: Listenable.merge([title, notes]),
      builder: (context, _) => ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            title.text.trim().isEmpty ? context.l10n.sessionsUntitled : title.text.trim(),
            style: theme.textTheme.headlineSmall,
          ),
          if (wallClock != null)
            Text(formatLongDateTime(wallClock!, Localizations.localeOf(context))),
          const SizedBox(height: 12),
          MarkdownView(key: const Key('session-notes-preview'), data: notes.text),
        ],
      ),
    );
  }
}
