import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/character_format.dart' show abilityAbbreviation;
import '../../domain/class_theme.dart';
import '../../models.dart';

String describeCharacterChoice(
  Dnd5eLocalizations l,
  CharacterChoice choice, {
  CharacterOptionCost? Function(String index)? costOf,
}) {
  String withCost(String index, String name) {
    final cost = costOf?.call(index);
    return cost == null ? name : '$name (${cost.label})';
  }

  if (choice.feat != null) {
    final ability = choice.ability;
    final name = withCost(choice.feat!.index, choice.feat!.name);
    return ability == null ? name : '$name (+1 ${abilityAbbreviation(l, ability)})';
  }
  if (choice.asi.isNotEmpty) {
    return [
      for (final key in abilityKeys)
        if ((choice.asi[key] ?? 0) > 0) '+${choice.asi[key]} ${abilityAbbreviation(l, key)}',
    ].join(', ');
  }
  final names = choice.selected.map((s) => withCost(s.index, s.name)).join(', ');
  final replaced = choice.replaced.map((r) => r.name).join(', ');
  if (replaced.isEmpty) return names.isEmpty ? '—' : names;
  return names.isEmpty
      ? l.levelUpChoicesReplaces(replaced)
      : l.levelUpChoicesNamesReplacing(names, replaced);
}

class CharacterChoicesSection extends StatelessWidget {
  const CharacterChoicesSection({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final choices = [...character.choices]
      ..sort((a, b) {
        final byLevel = a.level.compareTo(b.level);
        return byLevel != 0 ? byLevel : a.classIndex.compareTo(b.classIndex);
      });
    final multiclass = character.classes.length > 1;
    final groups = <String, List<CharacterChoice>>{};
    for (final choice in choices) {
      final className =
          character.classes
              .where((c) => c.classIndex == choice.classIndex)
              .map((c) => c.localizedName)
              .firstOrNull ??
          classThemes[choice.classIndex]?.label ??
          choice.classIndex;
      final title = choice.level == 0
          ? l.levelUpChoicesRaceBackground
          : multiclass
          ? l.levelUpChoicesClassLevel(className, choice.level)
          : l.levelUpChoicesLevel(choice.level);
      groups.putIfAbsent(title, () => []).add(choice);
    }
    final theme = Theme.of(context);
    return Column(
      key: const Key('sheet-choices'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader.flush(l.levelUpChoicesTitle),
        if (choices.isEmpty) Text(l.levelUpChoicesEmpty, style: theme.textTheme.bodyMedium),
        for (final entry in groups.entries) ...[
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 2),
            child: Text(entry.key, style: theme.textTheme.labelLarge),
          ),
          for (final choice in entry.value)
            ListTile(
              key: Key('sheet-choice-${choice.level}-${choice.key}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(choice.displayName),
              subtitle: Text(describeCharacterChoice(l, choice, costOf: character.optionCost)),
            ),
        ],
      ],
    );
  }
}
