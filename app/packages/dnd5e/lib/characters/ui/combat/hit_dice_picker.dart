import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import '../character_tabs.dart' show titleFromSpellIndex;
import 'combat_support.dart';

String restClassName(CharacterDetail character, String classIndex) {
  for (final c in character.classes) {
    if (c.classIndex == classIndex) return c.localizedName;
  }
  return titleFromSpellIndex(classIndex);
}

class HitDicePicker extends StatelessWidget {
  const HitDicePicker({
    super.key,
    required this.character,
    required this.spent,
    required this.onChanged,
    this.reserved = const {},
    this.keyPrefix = 'hit-dice',
  });

  final CharacterDetail character;
  final Map<String, int> spent;
  final Map<String, int> reserved;
  final String keyPrefix;
  final void Function(String classIndex, int count) onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final dice = character.sheet.hitDice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (dice.isEmpty) Text(l.restNoHitDice),
        for (final d in dice)
          Row(
            key: Key('$keyPrefix-${d.classIndex}'),
            children: [
              Expanded(
                child: Text(
                  l.restHitDiceLine(
                    restClassName(character, d.classIndex),
                    d.die,
                    d.remaining,
                    d.total,
                  ),
                ),
              ),
              IconButton(
                key: Key('$keyPrefix-${d.classIndex}-minus'),
                tooltip: l.restLess,
                onPressed: (spent[d.classIndex] ?? 0) > 0
                    ? () => onChanged(d.classIndex, spent[d.classIndex]! - 1)
                    : null,
                icon: const Icon(Icons.remove_circle_outline),
              ),
              SizedBox(
                width: 24,
                child: Text(
                  '${spent[d.classIndex] ?? 0}',
                  textAlign: TextAlign.center,
                  style: numericStyle(Theme.of(context).textTheme.bodyMedium),
                ),
              ),
              IconButton(
                key: Key('$keyPrefix-${d.classIndex}-plus'),
                tooltip: l.restMore,
                onPressed: (spent[d.classIndex] ?? 0) + (reserved[d.classIndex] ?? 0) < d.remaining
                    ? () => onChanged(d.classIndex, (spent[d.classIndex] ?? 0) + 1)
                    : null,
                icon: const Icon(Icons.add_circle_outline),
              ),
            ],
          ),
      ],
    );
  }
}

String? expectedShortRestHealing(CharacterDetail character, Map<String, int> spent) {
  final parts = <String>[];
  var total = 0;
  for (final d in character.sheet.hitDice) {
    final count = spent[d.classIndex] ?? 0;
    if (count <= 0) continue;
    parts.add('${count}d${d.die}');
    total += count;
  }
  if (parts.isEmpty) return null;
  final bonus = total * (character.sheet.abilities['con']?.modifier ?? 0);
  final dice = parts.join(' + ');
  if (bonus == 0) return dice;
  return bonus > 0 ? '$dice + $bonus' : '$dice - ${-bonus}';
}
