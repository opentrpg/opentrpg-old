import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/requirement_chips.dart';

import '../../../catalog/domain/catalog_format.dart' show spellLevelLabel;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/level_up_controller.dart';
import '../../models.dart';
import 'level_up_widgets.dart';

const levelUpSearchThreshold = 8;

class LevelUpOptionList extends StatefulWidget {
  const LevelUpOptionList({
    super.key,
    required this.state,
    required this.choice,
    required this.selection,
    required this.controller,
  });

  final LevelUpState state;
  final LevelUpChoice choice;
  final LevelUpSelection selection;
  final LevelUpController controller;

  @override
  State<LevelUpOptionList> createState() => _LevelUpOptionListState();
}

class _LevelUpOptionListState extends State<LevelUpOptionList> {
  String _query = '';
  int? _level;
  bool _availableOnly = false;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final state = widget.state;
    final choice = widget.choice;
    if (state.availableOptions(choice).isEmpty) {
      return Text(choice.replacementOnly ? l.levelUpChoiceNothingNew : l.levelUpChoiceNoOptions);
    }
    final spells = choice.kind.isSpells;
    final searchable = spells || choice.options.length > levelUpSearchThreshold;
    final levels = spells
        ? ({for (final o in choice.options) ?o.spellLevel}.toList()..sort())
        : const <int>[];
    final query = _query.trim().toLowerCase();
    final visible = [
      for (final o in state.availableOptions(choice))
        if ((query.isEmpty || o.name.toLowerCase().contains(query)) &&
            (_level == null || o.spellLevel == _level) &&
            (!_availableOnly || o.availableNow))
          o,
    ];
    final someUnavailable = state.availableOptions(choice).any((o) => !o.availableNow);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (searchable)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: TextField(
              key: Key('levelup-search-${choice.key}'),
              decoration: InputDecoration(
                prefixIcon: const Icon(Icons.search),
                hintText: l.levelUpChoiceSearch,
              ),
              onChanged: (value) => setState(() => _query = value),
            ),
          ),
        if (searchable && someUnavailable)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: AvailableNowFilter(
              key: Key('levelup-available-${choice.key}'),
              selected: _availableOnly,
              onChanged: (value) => setState(() => _availableOnly = value),
            ),
          ),
        if (levels.length > 1)
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              ChoiceChip(
                key: const Key('levelup-level-all'),
                label: Text(l.levelUpChoiceAll),
                selected: _level == null,
                onSelected: (_) => setState(() => _level = null),
              ),
              for (final level in levels)
                ChoiceChip(
                  key: Key('levelup-level-$level'),
                  label: Text(spellLevelLabel(l, level)),
                  selected: _level == level,
                  onSelected: (on) => setState(() => _level = on ? level : null),
                ),
            ],
          ),
        if (visible.isEmpty)
          Padding(padding: const EdgeInsets.all(16), child: Text(l.levelUpChoiceNoMatch)),
        for (final option in visible)
          LevelUpOptionCard(
            key: Key('levelup-option-${choice.key}-${option.index}'),
            option: option,
            showSpellLevel: spells,
            selected: widget.selection.selected.contains(option.index),
            onTap: () => widget.controller.toggleOption(choice, option.index),
          ),
      ],
    );
  }
}
