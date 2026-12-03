import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../../../l10n/core_localizations.dart';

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
  help;

  String labelIn(CoreLocalizations l10n) => switch (this) {
    move => l10n.mapsShortcutMove,
    newPin => l10n.mapsShortcutNewPin,
    reveal => l10n.mapsShortcutReveal,
    cover => l10n.mapsShortcutCover,
    undo => l10n.mapsShortcutUndo,
    brushSmaller => l10n.mapsShortcutBrushSmaller,
    brushBigger => l10n.mapsShortcutBrushBigger,
    bringToTable => l10n.mapsShortcutBringToTable,
    pauseTable => l10n.mapsShortcutPauseTable,
    viewAsPlayers => l10n.mapsShortcutViewAsPlayers,
    help => l10n.mapsShortcutHelp,
  };
}

enum TableShortcutGroup {
  tools,
  fog,
  table,
  help;

  String labelIn(CoreLocalizations l10n) => switch (this) {
    tools => l10n.mapsShortcutGroupTools,
    fog => l10n.mapsShortcutGroupFog,
    table => l10n.mapsShortcutGroupTable,
    help => l10n.mapsShortcutGroupHelp,
  };
}

class TableShortcut {
  const TableShortcut({
    required this.command,
    required this.keys,
    required this.keyLabel,
    required this.group,
  });

  final TableCommand command;
  final List<ShortcutActivator> keys;
  final String keyLabel;
  final TableShortcutGroup group;

  String keyLabelIn(CoreLocalizations l10n) =>
      command == TableCommand.help ? l10n.mapsShortcutHelpKeys : keyLabel;

  bool get isSingleKey => keys.every(
    (key) =>
        key is CharacterActivator && !key.control && !key.meta && !key.alt ||
        key is SingleActivator && !key.control && !key.meta && !key.alt,
  );
}

const tableShortcuts = <TableShortcut>[
  TableShortcut(
    command: TableCommand.move,
    keys: [SingleActivator(LogicalKeyboardKey.keyV)],
    keyLabel: 'V',
    group: TableShortcutGroup.tools,
  ),
  TableShortcut(
    command: TableCommand.newPin,
    keys: [SingleActivator(LogicalKeyboardKey.keyN)],
    keyLabel: 'N',
    group: TableShortcutGroup.tools,
  ),
  TableShortcut(
    command: TableCommand.reveal,
    keys: [SingleActivator(LogicalKeyboardKey.keyR)],
    keyLabel: 'R',
    group: TableShortcutGroup.tools,
  ),
  TableShortcut(
    command: TableCommand.cover,
    keys: [SingleActivator(LogicalKeyboardKey.keyC)],
    keyLabel: 'C',
    group: TableShortcutGroup.tools,
  ),
  TableShortcut(
    command: TableCommand.undo,
    keys: [
      SingleActivator(LogicalKeyboardKey.keyZ, control: true),
      SingleActivator(LogicalKeyboardKey.keyZ, meta: true),
    ],
    keyLabel: 'Ctrl+Z',
    group: TableShortcutGroup.fog,
  ),
  TableShortcut(
    command: TableCommand.brushSmaller,
    keys: [CharacterActivator('['), SingleActivator(LogicalKeyboardKey.bracketLeft)],
    keyLabel: '[',
    group: TableShortcutGroup.fog,
  ),
  TableShortcut(
    command: TableCommand.brushBigger,
    keys: [CharacterActivator(']'), SingleActivator(LogicalKeyboardKey.bracketRight)],
    keyLabel: ']',
    group: TableShortcutGroup.fog,
  ),
  TableShortcut(
    command: TableCommand.viewAsPlayers,
    keys: [SingleActivator(LogicalKeyboardKey.keyJ)],
    keyLabel: 'J',
    group: TableShortcutGroup.fog,
  ),
  TableShortcut(
    command: TableCommand.bringToTable,
    keys: [SingleActivator(LogicalKeyboardKey.keyL)],
    keyLabel: 'L',
    group: TableShortcutGroup.table,
  ),
  TableShortcut(
    command: TableCommand.pauseTable,
    keys: [SingleActivator(LogicalKeyboardKey.keyB)],
    keyLabel: 'B',
    group: TableShortcutGroup.table,
  ),
  TableShortcut(
    command: TableCommand.help,
    keys: [CharacterActivator('?'), SingleActivator(LogicalKeyboardKey.f1)],
    keyLabel: '? o F1',
    group: TableShortcutGroup.help,
  ),
];
