import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/rest_descriptions.dart';
import '../../models.dart';
import 'hit_dice_picker.dart';
import 'rest_entity_repair.dart';
import 'rest_replacement_fields.dart';

typedef RestRequestAnswer = ({
  Map<String, int> hitDice,
  List<Map<String, Object>> replacements,
  Map<String, Object>? entityHitDice,
});

class RestRequestSheet extends StatefulWidget {
  const RestRequestSheet({
    super.key,
    required this.character,
    this.kind = Dnd5eRest.short,
    this.choices = const [],
  });

  final CharacterDetail character;

  final String kind;

  final List<LevelUpChoice> choices;

  @override
  State<RestRequestSheet> createState() => _RestRequestSheetState();
}

class _RestRequestSheetState extends State<RestRequestSheet> {
  final Map<String, int> _spent = {};
  final Map<String, int> _entitySpent = {};
  final Map<RestReplacementSlot, String> _replaced = {};
  final Map<RestReplacementSlot, String> _selected = {};

  bool get _long => widget.kind == Dnd5eRest.long;

  RestRequestAnswer get _answer => (
    hitDice: {
      for (final e in _spent.entries)
        if (e.value > 0) e.key: e.value,
    },
    replacements: [
      for (final choice in widget.choices)
        if (_pairs(choice) case final pairs when pairs.isNotEmpty)
          {
            'key': choice.key,
            'selected': [for (final p in pairs) p.selected],
            'replaced': [for (final p in pairs) p.replaced],
          },
    ],
    entityHitDice: _long
        ? null
        : entityHitDicePayload(hitDiceRepairTarget(widget.character), _entitySpent),
  );

  List<({String replaced, String selected})> _pairs(LevelUpChoice choice) => [
    for (var i = 0; i < RestReplacementFields.slotsOf(choice); i++)
      if (_replaced[(key: choice.key, slot: i)] case final old?)
        if (_selected[(key: choice.key, slot: i)] case final chosen?)
          (replaced: old, selected: chosen),
  ];

  void _setReplaced(RestReplacementSlot slot, String? index) => setState(() {
    if (index == null) {
      _replaced.remove(slot);
      _selected.remove(slot);
    } else {
      _replaced[slot] = index;
    }
  });

  void _setSelected(RestReplacementSlot slot, String? index) => setState(() {
    if (index == null) {
      _selected.remove(slot);
    } else {
      _selected[slot] = index;
    }
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final healing = expectedShortRestHealing(widget.character, _spent);
    return SafeArea(
      child: SingleChildScrollView(
        key: const Key('rest-request-sheet'),
        padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _long ? l.restRequestLongTitle : l.restRequestShort,
              style: theme.textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            if (_long)
              Text(
                l.restRequestLongMessage(
                  widget.character.sheet.recoversAllHitDice ? 'all' : 'half',
                ),
              )
            else ...[
              Text(l.restRequestSheetPrompt),
              const SizedBox(height: 8),
              HitDicePicker(
                character: widget.character,
                spent: _spent,
                reserved: _entitySpent,
                onChanged: (classIndex, count) => setState(() => _spent[classIndex] = count),
              ),
              if (hitDiceRepairTarget(widget.character) case final entity?)
                RestEntityRepair(
                  character: widget.character,
                  entity: entity,
                  spent: _entitySpent,
                  reserved: _spent,
                  onChanged: (classIndex, count) =>
                      setState(() => _entitySpent[classIndex] = count),
                ),
              const SizedBox(height: 8),
              Text(
                healing == null ? l.restRequestNoHitDice : l.restRequestHealing(healing),
                key: const Key('rest-request-healing'),
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              Text(l.restRequestAfterApproval, style: theme.textTheme.bodySmall),
            ],
            if (widget.choices.isNotEmpty)
              RestReplacementFields(
                choices: widget.choices,
                replaced: _replaced,
                selected: _selected,
                onReplaced: _setReplaced,
                onSelected: _setSelected,
              ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(onPressed: () => Navigator.of(context).pop(), child: Text(l.restCancel)),
                const SizedBox(width: 8),
                FilledButton(
                  key: Key('rest-request-${widget.kind}-confirm'),
                  onPressed: () => Navigator.of(context).pop(_answer),
                  child: Text(_long ? l.restRequestConfirm : l.restRequestSheetConfirm),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
