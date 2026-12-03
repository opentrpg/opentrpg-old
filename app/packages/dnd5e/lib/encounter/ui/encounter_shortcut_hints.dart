import 'package:opentrpg_core/features/maps/ui/workbench/table_shortcuts.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'tool_rail.dart';

List<TableShortcutHint> encounterShortcutHints(
  Dnd5eLocalizations l, {
  required bool wide,
  required bool npc,
}) {
  final fight = l.encounterHintGroupFight;
  final windows = l.encounterHintGroupWindows;
  return [
    TableShortcutHint(keyLabel: 'T', label: l.encounterHintNext, group: fight),
    TableShortcutHint(
      keyLabel: l.encounterShortcutShiftT,
      label: l.encounterHintPrevious,
      group: fight,
    ),
    TableShortcutHint(
      keyLabel: wide ? l.encounterShortcutShiftI : 'I',
      label: l.encounterHintRoll,
      group: fight,
    ),
    TableShortcutHint(
      keyLabel: 'Esc',
      label: wide ? l.encounterHintEscWide : l.encounterHintEscNarrow,
      group: fight,
    ),
    if (wide) ...[
      for (final tool in TableTool.values)
        if (tool != TableTool.npc || npc)
          TableShortcutHint(
            keyLabel: tool.keyLabel,
            label: l.encounterHintToggleWindow(toolLabel(l, tool)),
            group: windows,
          ),
      TableShortcutHint(keyLabel: l.encounterHintPinKey, label: l.encounterHintPin, group: windows),
      TableShortcutHint(
        keyLabel: l.encounterHintDividersKey,
        label: l.encounterHintDividers,
        group: windows,
      ),
      TableShortcutHint(
        keyLabel: l.encounterHintMemoryKey,
        label: l.encounterHintMemory,
        group: windows,
      ),
    ],
  ];
}
