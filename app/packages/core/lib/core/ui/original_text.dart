import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../catalog/content_original.dart';
import 'detail_text.dart';
import 'pack_markdown.dart';

class OriginalText extends StatefulWidget {
  const OriginalText({
    super.key,
    required this.shown,
    required this.original,
    required this.field,
    this.rich = true,
    this.onCatalogLink,
  });

  final List<String> shown;
  final ContentOriginal? original;
  final String field;
  final bool rich;
  final CatalogLinkHandler? onCatalogLink;

  static bool differs(List<String> shown, List<String> original) {
    String joined(List<String> texts) => texts.map((t) => t.trim()).join('\n').trim();
    final source = joined(original);
    return source.isNotEmpty && source != joined(shown);
  }

  @override
  State<OriginalText> createState() => _OriginalTextState();
}

class _OriginalTextState extends State<OriginalText> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final original = widget.original?.paragraphs(widget.field) ?? const <String>[];
    if (!OriginalText.differs(widget.shown, original)) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextButton.icon(
          key: const Key('original-text-toggle'),
          onPressed: () => setState(() => _open = !_open),
          icon: Icon(_open ? Icons.expand_less : Icons.translate),
          label: Text(_open ? l.originalTextHide : l.originalTextShow),
        ),
        if (_open)
          KeyedSubtree(
            key: const Key('original-text'),
            child: widget.rich
                ? Paragraphs(original, style: style, onCatalogLink: widget.onCatalogLink)
                : Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(original.join('\n'), style: style),
                  ),
          ),
      ],
    );
  }
}
