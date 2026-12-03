import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:pdfrx/pdfrx.dart';

import '../../../core/theme/tokens.dart';
import '../../../core/theme/typography.dart';
import '../../../l10n/core_l10n.dart';

class LibraryPdfSearchButton extends StatelessWidget {
  const LibraryPdfSearchButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.stoneRaised.withValues(alpha: 0.85),
      shape: CircleBorder(side: BorderSide(color: tokens.rune)),
      child: IconButton(
        key: const Key('library-pdf-search-open'),
        tooltip: context.l10n.libraryPdfSearchTooltip,
        visualDensity: VisualDensity.compact,
        onPressed: onPressed,
        icon: const Icon(Icons.search, size: 20),
      ),
    );
  }
}

class LibraryPdfSearchBar extends StatelessWidget {
  const LibraryPdfSearchBar({
    super.key,
    required this.query,
    required this.focusNode,
    required this.searcher,
    required this.onChanged,
    required this.onNext,
    required this.onPrevious,
    required this.onClose,
  });

  final TextEditingController query;
  final FocusNode focusNode;

  final PdfTextSearcher? searcher;
  final ValueChanged<String> onChanged;
  final VoidCallback onNext;
  final VoidCallback onPrevious;
  final VoidCallback onClose;

  String? status(CoreLocalizations strings) {
    if (query.text.trim().isEmpty) return null;
    final searcher = this.searcher;
    if (searcher == null) return strings.libraryPdfOpening;
    final count = searcher.matches.length;
    final current = searcher.currentIndex;
    if (count == 0) {
      return searcher.isSearching ? strings.libraryPdfSearching : strings.libraryPdfNoResults;
    }
    final position = current == null ? '–' : '${current + 1}';
    return '$position / $count${searcher.isSearching ? '…' : ''}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final status = this.status(context.l10n);
    final hasMatches = searcher?.hasMatches ?? false;
    return Material(
      key: const Key('library-pdf-search-bar'),
      color: tokens.stoneRaised,
      elevation: 3,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: tokens.rune),
      ),
      child: Padding(
        padding: const EdgeInsets.only(left: 10, right: 2),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 180,
              child: CallbackShortcuts(
                bindings: {
                  const SingleActivator(LogicalKeyboardKey.escape): onClose,
                  const SingleActivator(LogicalKeyboardKey.enter, shift: true): onPrevious,
                  const SingleActivator(LogicalKeyboardKey.arrowUp): onPrevious,
                  const SingleActivator(LogicalKeyboardKey.arrowDown): onNext,
                },
                child: TextField(
                  key: const Key('library-pdf-search-field'),
                  controller: query,
                  focusNode: focusNode,
                  autofocus: true,
                  onChanged: onChanged,
                  onSubmitted: (_) {
                    onNext();
                    focusNode.requestFocus();
                  },
                  textInputAction: TextInputAction.search,
                  style: theme.textTheme.bodyMedium,
                  decoration: InputDecoration(
                    hintText: context.l10n.libraryPdfSearchHint,
                    isDense: true,
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                  ),
                ),
              ),
            ),
            if (status != null)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Text(
                  status,
                  key: const Key('library-pdf-search-status'),
                  style: theme.textTheme.labelMedium
                      ?.merge(AppTypography.numeric)
                      .copyWith(color: tokens.boneMuted),
                ),
              ),
            IconButton(
              key: const Key('library-pdf-search-previous'),
              tooltip: context.l10n.libraryPdfPrevious,
              visualDensity: VisualDensity.compact,
              onPressed: hasMatches ? onPrevious : null,
              icon: const Icon(Icons.keyboard_arrow_up),
            ),
            IconButton(
              key: const Key('library-pdf-search-next'),
              tooltip: context.l10n.libraryPdfNext,
              visualDensity: VisualDensity.compact,
              onPressed: hasMatches ? onNext : null,
              icon: const Icon(Icons.keyboard_arrow_down),
            ),
            IconButton(
              key: const Key('library-pdf-search-close'),
              tooltip: context.l10n.libraryPdfClose,
              visualDensity: VisualDensity.compact,
              onPressed: onClose,
              icon: const Icon(Icons.close, size: 18),
            ),
          ],
        ),
      ),
    );
  }
}
