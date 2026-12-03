import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

typedef RestReplacementSlot = ({String key, int slot});

class RestReplacementFields extends StatelessWidget {
  const RestReplacementFields({
    super.key,
    required this.choices,
    required this.replaced,
    required this.selected,
    required this.onReplaced,
    required this.onSelected,
  });

  final List<LevelUpChoice> choices;

  final Map<RestReplacementSlot, String> replaced;

  final Map<RestReplacementSlot, String> selected;

  final void Function(RestReplacementSlot slot, String? index) onReplaced;

  final void Function(RestReplacementSlot slot, String? index) onSelected;

  static int slotsOf(LevelUpChoice choice) {
    final count = choice.replace?.count ?? 1;
    return count < choice.known.length ? count : choice.known.length;
  }

  bool _usedElsewhere(
    Map<RestReplacementSlot, String> map,
    RestReplacementSlot slot,
    String index,
  ) => map.entries.any((e) => e.key.key == slot.key && e.key.slot != slot.slot && e.value == index);

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    return Column(
      key: const Key('rest-replacements'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader(
          l.restRequestReplacementsTitle,
          padding: const EdgeInsets.only(top: 12, bottom: 4),
        ),
        Text(l.restRequestReplacementsHint, style: theme.textTheme.bodySmall),
        for (final choice in choices) ...[
          const SizedBox(height: 8),
          Text(choice.name, style: theme.textTheme.titleSmall),
          for (var i = 0; i < slotsOf(choice); i++) ..._slot(l, choice, (key: choice.key, slot: i)),
        ],
      ],
    );
  }

  List<Widget> _slot(Dnd5eLocalizations l, LevelUpChoice choice, RestReplacementSlot slot) => [
    DropdownButtonFormField<String?>(
      key: Key('rest-replace-old-${choice.key}-${slot.slot}'),
      initialValue: replaced[slot],
      decoration: InputDecoration(labelText: l.restRequestReplaceOld),
      items: [
        DropdownMenuItem(value: null, child: Text(l.restRequestReplaceKeep)),
        for (final known in choice.known)
          if (!_usedElsewhere(replaced, slot, known.index))
            DropdownMenuItem(value: known.index, child: Text(known.name)),
      ],
      onChanged: (value) => onReplaced(slot, value),
    ),
    if (replaced[slot] != null)
      DropdownButtonFormField<String?>(
        key: Key('rest-replace-new-${choice.key}-${slot.slot}'),
        initialValue: selected[slot],
        decoration: InputDecoration(labelText: l.restRequestReplaceNew),
        items: [
          for (final option in choice.options)
            if (option.eligible && !_usedElsewhere(selected, slot, option.index))
              DropdownMenuItem(value: option.index, child: Text(option.name)),
        ],
        onChanged: (value) => onSelected(slot, value),
      ),
  ];
}
