import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../catalog/data/models.dart' show BackgroundTable;
import '../../../catalog/ui/table_entry_tags.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';
import 'personality_text_field.dart';

class PersonalityBlock extends StatelessWidget {
  const PersonalityBlock({
    super.key,
    required this.kind,
    required this.entries,
    required this.tags,
    required this.values,
    required this.onRoll,
    required this.onToggle,
    required this.onText,
  });

  final PersonalityKind kind;
  final List<String> entries;

  final List<Map<String, String>> tags;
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
                  icon: const AppIcon(AppIcons.dice, size: 18),
                  label: Text(l.wizardPersonalityRollDie(entries.length)),
                ),
        ),
        for (var i = 0; i < entries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: TaggedTile(
              tags: i < tags.length ? tags[i] : const {},
              tagKeyPrefix: 'personality-${kind.name}-$i-tag',
              tile: SelectionTile(
                key: Key('personality-${kind.name}-$i'),
                wrap: true,
                label: '${i + 1}. ${entries[i]}',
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

class TaggedTile extends StatelessWidget {
  const TaggedTile({super.key, required this.tile, required this.tags, required this.tagKeyPrefix});

  final Widget tile;

  final Map<String, String> tags;

  final String tagKeyPrefix;

  @override
  Widget build(BuildContext context) => tags.isEmpty
      ? tile
      : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            tile,
            Padding(
              padding: const EdgeInsets.only(top: 4, left: 12),
              child: TableEntryTags(tags: tags, keyPrefix: tagKeyPrefix),
            ),
          ],
        );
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
                  icon: const AppIcon(AppIcons.dice, size: 18),
                  label: Text(l.wizardPersonalityRollDie(table.entries.length)),
                ),
        ),
        for (var i = 0; i < table.entries.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: TaggedTile(
              tags: table.entries[i].tags,
              tagKeyPrefix: 'personality-table-${table.key}-$i-tag',
              tile: SelectionTile(
                key: Key('personality-table-${table.key}-$i'),
                wrap: true,
                label: '${i + 1}. ${table.entries[i].text}',
                state: detail == backgroundTableDetail(table, table.entries[i].text)
                    ? SelectionState.selected
                    : SelectionState.available,
                onTap: () => onToggle(table.entries[i].text),
              ),
            ),
          ),
      ],
    );
  }
}
