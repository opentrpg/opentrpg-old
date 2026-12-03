import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/theme/typography.dart';
import '../../../../l10n/core_l10n.dart';
import 'table_shortcut_hints.dart';
import 'table_shortcut_registry.dart';

Future<void> showTableShortcutSheet(
  BuildContext context, {
  List<TableShortcut> shortcuts = tableShortcuts,
}) {
  final hints = TableShortcutHints.of(context);
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      final l10n = dialogContext.l10n;
      final tokens = dialogContext.tokens;
      final groups = <String, List<({String key, String keyLabel, String label})>>{};
      for (final (i, hint) in hints.indexed) {
        (groups[hint.group] ??= []).add((
          key: 'hint-$i',
          keyLabel: hint.keyLabel,
          label: hint.label,
        ));
      }
      for (final shortcut in shortcuts) {
        (groups[shortcut.group.labelIn(l10n)] ??= []).add((
          key: shortcut.command.name,
          keyLabel: shortcut.keyLabelIn(l10n),
          label: shortcut.command.labelIn(l10n),
        ));
      }
      return AlertDialog(
        key: const Key('table-shortcuts-sheet'),
        title: Text(hints.isEmpty ? l10n.mapsShortcutsTitle : l10n.mapsShortcutsTitleWithHints),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final MapEntry(key: group, value: entries) in groups.entries) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: Text(group, style: theme.textTheme.titleSmall),
                  ),
                  for (final shortcut in entries)
                    Padding(
                      key: Key('table-shortcut-${shortcut.key}'),
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 84,
                            child: Text(
                              shortcut.keyLabel,
                              style: theme.textTheme.labelLarge
                                  ?.merge(AppTypography.numeric)
                                  .copyWith(color: tokens.emberText),
                            ),
                          ),
                          Expanded(child: Text(shortcut.label)),
                        ],
                      ),
                    ),
                ],
                const SizedBox(height: 12),
                Text(
                  l10n.mapsShortcutsTypingNote,
                  style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(l10n.mapsShortcutsClose),
          ),
        ],
      );
    },
  );
}
