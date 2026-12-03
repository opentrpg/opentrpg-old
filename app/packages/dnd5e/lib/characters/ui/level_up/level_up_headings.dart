import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show Paragraphs;

class LevelUpStepList extends StatelessWidget {
  const LevelUpStepList({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: children);
  }
}

class LevelUpNote extends StatelessWidget {
  const LevelUpNote(this.text, {super.key, this.rich = false, this.warning});

  static const headingPadding = EdgeInsets.only(top: 8, bottom: 12);

  final String? text;
  final bool rich;
  final String? warning;

  static LevelUpNote? of(String? text, {bool rich = false, String? warning}) =>
      (text?.isNotEmpty ?? false) || (warning?.isNotEmpty ?? false)
      ? LevelUpNote(text, rich: rich, warning: warning)
      : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodyMedium?.copyWith(color: context.tokens.boneMuted);
    final note = text;
    final alert = warning;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (note != null && note.isNotEmpty)
          rich ? Paragraphs.text(note, style: muted) : Text(note, style: muted),
        if (alert != null && alert.isNotEmpty)
          Padding(
            padding: EdgeInsets.only(top: note == null || note.isEmpty ? 0 : 4),
            child: Text(
              alert,
              key: const Key('levelup-choice-warning'),
              style: theme.textTheme.bodySmall?.copyWith(color: context.tokens.blood),
            ),
          ),
      ],
    );
  }
}
