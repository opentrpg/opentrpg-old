import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/theme/typography.dart';

/// What a key of the map table does.
enum TableCommand {
  move,
  newPin,
  reveal,
  cover,
  undo,
  brushSmaller,
  brushBigger,
  bringToTable,
  pauseTable,
  viewAsPlayers,
  help,
}

/// One entry of the shortcut registry: the [keys] that trigger it, what the
/// sheet shows ([keyLabel], [label]) and its [group] in the sheet.
class TableShortcut {
  const TableShortcut({
    required this.command,
    required this.keys,
    required this.keyLabel,
    required this.label,
    required this.group,
  });

  final TableCommand command;
  final List<ShortcutActivator> keys;
  final String keyLabel;
  final String label;
  final String group;

  /// Whether a single key without modifiers triggers it: those are off while
  /// a text field has the focus.
  bool get isSingleKey => keys.every(
    (key) =>
        key is CharacterActivator && !key.control && !key.meta && !key.alt ||
        key is SingleActivator && !key.control && !key.meta && !key.alt,
  );
}

/// The keys of the map table. The sheet of "?" is generated from this list,
/// so it never tells a shortcut that does not exist.
const tableShortcuts = <TableShortcut>[
  TableShortcut(
    command: TableCommand.move,
    keys: [SingleActivator(LogicalKeyboardKey.keyV)],
    keyLabel: 'V',
    label: 'Mover: arrastra el mapa o un punto',
    group: 'Herramientas',
  ),
  TableShortcut(
    command: TableCommand.newPin,
    keys: [SingleActivator(LogicalKeyboardKey.keyN)],
    keyLabel: 'N',
    label: 'Nuevo punto: haz clic donde va',
    group: 'Herramientas',
  ),
  TableShortcut(
    command: TableCommand.reveal,
    keys: [SingleActivator(LogicalKeyboardKey.keyR)],
    keyLabel: 'R',
    label: 'Revelar: pinta para quitar la niebla',
    group: 'Herramientas',
  ),
  TableShortcut(
    command: TableCommand.cover,
    keys: [SingleActivator(LogicalKeyboardKey.keyC)],
    keyLabel: 'C',
    label: 'Cubrir: pinta para poner niebla',
    group: 'Herramientas',
  ),
  TableShortcut(
    command: TableCommand.undo,
    keys: [
      SingleActivator(LogicalKeyboardKey.keyZ, control: true),
      SingleActivator(LogicalKeyboardKey.keyZ, meta: true),
    ],
    keyLabel: 'Ctrl+Z',
    label: 'Deshacer el último trazo de niebla',
    group: 'Niebla',
  ),
  TableShortcut(
    command: TableCommand.brushSmaller,
    keys: [CharacterActivator('['), SingleActivator(LogicalKeyboardKey.bracketLeft)],
    keyLabel: '[',
    label: 'Pincel más pequeño',
    group: 'Niebla',
  ),
  TableShortcut(
    command: TableCommand.brushBigger,
    keys: [CharacterActivator(']'), SingleActivator(LogicalKeyboardKey.bracketRight)],
    keyLabel: ']',
    label: 'Pincel más grande',
    group: 'Niebla',
  ),
  TableShortcut(
    command: TableCommand.viewAsPlayers,
    keys: [SingleActivator(LogicalKeyboardKey.keyJ)],
    keyLabel: 'J',
    label: 'Ver como jugadores',
    group: 'Niebla',
  ),
  TableShortcut(
    command: TableCommand.bringToTable,
    keys: [SingleActivator(LogicalKeyboardKey.keyL)],
    keyLabel: 'L',
    label: 'Llevar a la mesa lo que ves',
    group: 'La mesa',
  ),
  TableShortcut(
    command: TableCommand.pauseTable,
    keys: [SingleActivator(LogicalKeyboardKey.keyB)],
    keyLabel: 'B',
    label: 'Pausar la mesa o volver a mostrarla',
    group: 'La mesa',
  ),
  TableShortcut(
    command: TableCommand.help,
    keys: [CharacterActivator('?'), SingleActivator(LogicalKeyboardKey.f1)],
    keyLabel: '? o F1',
    label: 'Esta hoja de atajos',
    group: 'Ayuda',
  ),
];

/// A key that a game system adds around the map table (the turn of a fight):
/// the system handles it, the sheet of "?" shows it with the table's own.
class TableShortcutHint {
  const TableShortcutHint({required this.keyLabel, required this.label, required this.group});

  final String keyLabel;
  final String label;
  final String group;
}

/// The [TableShortcutHint]s of what wraps the map table, for the sheet of "?".
class TableShortcutHints extends InheritedWidget {
  const TableShortcutHints({super.key, required this.hints, required super.child});

  final List<TableShortcutHint> hints;

  static List<TableShortcutHint> of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TableShortcutHints>()?.hints ?? const [];

  @override
  bool updateShouldNotify(TableShortcutHints oldWidget) => oldWidget.hints != hints;
}

/// The commands that run again while their key is held down: the brush
/// size and undo. Any other one (a tool, the pause of the table) runs once
/// per press.
const repeatableTableCommands = {
  TableCommand.brushSmaller,
  TableCommand.brushBigger,
  TableCommand.undo,
};

/// Whether a text field has the focus: single-key shortcuts are then off, so
/// typing "r" in a search box never switches the tool.
bool textFieldHasFocus() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  return context.widget is EditableText ||
      context.findAncestorWidgetOfExactType<EditableText>() != null;
}

/// Runs the [TableCommand] of a key pressed inside [child], from
/// [shortcuts]. Single keys are ignored while a text field has the focus;
/// commands missing from [actions] (or with a null action) do nothing.
class TableShortcutScope extends StatelessWidget {
  const TableShortcutScope({
    super.key,
    required this.actions,
    required this.child,
    this.focusNode,
    this.shortcuts = tableShortcuts,
  });

  final Map<TableCommand, VoidCallback?> actions;
  final List<TableShortcut> shortcuts;
  final FocusNode? focusNode;
  final Widget child;

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final typing = textFieldHasFocus();
    final keyboard = HardwareKeyboard.instance;
    for (final shortcut in shortcuts) {
      if (typing && shortcut.isSingleKey) continue;
      if (!shortcut.keys.any((key) => key.accepts(event, keyboard))) continue;
      final action = actions[shortcut.command];
      if (action == null) return KeyEventResult.ignored;
      // Holding the key: swallowed, so it neither runs again nor bubbles up.
      if (event is KeyRepeatEvent && !repeatableTableCommands.contains(shortcut.command)) {
        return KeyEventResult.handled;
      }
      action();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) =>
      Focus(focusNode: focusNode, autofocus: true, onKeyEvent: _onKey, child: child);
}

/// The sheet of "?": the hints of what wraps the table ([TableShortcutHints]:
/// the windows of the tools, the fight) and every shortcut of [shortcuts],
/// by group. With hints it is "Herramientas de la mesa", the help of the
/// whole table; the bar of tools and the map open the same sheet.
Future<void> showTableShortcutSheet(
  BuildContext context, {
  List<TableShortcut> shortcuts = tableShortcuts,
}) {
  final hints = TableShortcutHints.of(context);
  return showDialog<void>(
  context: context,
  builder: (dialogContext) {
    final theme = Theme.of(dialogContext);
    final tokens = dialogContext.tokens;
    final groups = <String, List<({String key, String keyLabel, String label})>>{};
    for (final (i, hint) in hints.indexed) {
      (groups[hint.group] ??= []).add((key: 'hint-$i', keyLabel: hint.keyLabel, label: hint.label));
    }
    for (final shortcut in shortcuts) {
      (groups[shortcut.group] ??= []).add(
        (key: shortcut.command.name, keyLabel: shortcut.keyLabel, label: shortcut.label),
      );
    }
    return AlertDialog(
      key: const Key('table-shortcuts-sheet'),
      title: Text(hints.isEmpty ? 'Atajos' : 'Herramientas de la mesa'),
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
                'Las teclas de una letra no hacen nada mientras escribes en un campo.',
                style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialogContext).pop(), child: const Text('Cerrar')),
      ],
    );
  },
  );
}
