import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';

import '../../../catalog/data/models.dart' show BackgroundTable;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';
import 'personality_text_field.dart';

class PersonalityBlock extends StatelessWidget {
  const PersonalityBlock({
    super.key,
    required this.kind,
    required this.entries,
    required this.alignments,
    required this.values,
    required this.onRoll,
    required this.onToggle,
    required this.onText,
  });

  final PersonalityKind kind;
  final List<String> entries;

  final List<String?> alignments;
  final List<String> values;
  final VoidCallback onRoll;
  final ValueChanged<String> onToggle;
  final void Function(int slot, String text) onText;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final full = values.every((v) => v.trim().isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          kind.slots > 1 ? '${kind.labelOf(l)} (${kind.slots})' : kind.labelOf(l),
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          trailing: entries.isEmpty
              ? null
              : TextButton.icon(
                  key: Key('personality-roll-${kind.name}'),
                  onPressed: onRoll,
                  icon: const Icon(Icons.casino_outlined, size: 18),
                  label: Text(l.wizardPersonalityRollDie(entries.length)),
                ),
        ),
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: SelectionTile(
              key: Key('personality-${kind.name}-$i'),
              wrap: true,
              label: '${i + 1}. ${entries[i]}',
              caption: i < alignments.length && alignments[i] != null
                  ? idealAlignmentLabel(l, alignments[i]!)
                  : null,
              state: values.contains(entries[i])
                  ? SelectionState.selected
                  : full && kind.slots > 1
                  ? SelectionState.blocked
                  : SelectionState.available,
              onTap: !values.contains(entries[i]) && full && kind.slots > 1
                  ? null
                  : () => onToggle(entries[i]),
            ),
          ),
        for (var slot = 0; slot < values.length; slot++)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: PersonalityTextField(
              fieldKey: Key('personality-text-${kind.name}-$slot'),
              value: values[slot],
              label: kind.slots > 1 ? l.wizardPersonalityTrait(slot + 1) : kind.labelOf(l),
              maxLength: personalityTextMaxLength,
              onChanged: (text) => onText(slot, text),
            ),
          ),
      ],
    );
  }
}

class PersonalityTableBlock extends StatelessWidget {
  const PersonalityTableBlock({
    super.key,
    required this.table,
    required this.detail,
    required this.onRoll,
    required this.onToggle,
  });

  final BackgroundTable table;
  final String detail;
  final VoidCallback onRoll;
  final ValueChanged<String> onToggle;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          table.name,
          padding: const EdgeInsets.only(top: 20, bottom: 4),
          trailing: table.entries.isEmpty
              ? null
              : TextButton.icon(
                  key: Key('personality-roll-table-${table.key}'),
                  onPressed: onRoll,
                  icon: const Icon(Icons.casino_outlined, size: 18),
                  label: Text(l.wizardPersonalityRollDie(table.entries.length)),
                ),
        ),
        for (var i = 0; i < table.entries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: SelectionTile(
              key: Key('personality-table-${table.key}-$i'),
              wrap: true,
              label: '${i + 1}. ${table.entries[i]}',
              state: detail == backgroundTableDetail(table, table.entries[i])
                  ? SelectionState.selected
                  : SelectionState.available,
              onTap: () => onToggle(table.entries[i]),
            ),
          ),
      ],
    );
  }
}
