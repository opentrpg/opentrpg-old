import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'table_shortcut_registry.dart';

export 'table_shortcut_hints.dart';
export 'table_shortcut_registry.dart';
export 'table_shortcut_sheet.dart';

const repeatableTableCommands = {
  TableCommand.brushSmaller,
  TableCommand.brushBigger,
  TableCommand.undo,
};

bool textFieldHasFocus() {
  final context = FocusManager.instance.primaryFocus?.context;
  if (context == null) return false;
  return context.widget is EditableText ||
      context.findAncestorWidgetOfExactType<EditableText>() != null;
}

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
