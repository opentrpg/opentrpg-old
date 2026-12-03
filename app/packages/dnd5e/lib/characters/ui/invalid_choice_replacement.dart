import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../l10n/dnd5e_l10n.dart';
import '../domain/character_format.dart' show abilityAbbreviation;
import '../models.dart';
import 'level_up/level_up_widgets.dart';

class InvalidChoiceReplacement extends StatelessWidget {
  const InvalidChoiceReplacement({
    super.key,
    required this.choice,
    required this.reason,
    required this.picked,
    required this.ability,
    required this.onPick,
    required this.onAbility,
  });

  final LevelUpChoice choice;
  final String? reason;
  final String? picked;
  final String? ability;
  final ValueChanged<String> onPick;
  final ValueChanged<String> onAbility;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final pickedOption = picked == null ? null : choice.option(picked!);
    final increase = pickedOption?.abilityIncrease;
    return Padding(
      key: Key('replace-${choice.key}'),
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeader(
            choice.name,
            padding: LevelUpNote.headingPadding,
            subtitle: LevelUpNote.of(reason ?? choice.note, rich: reason == null),
          ),
          if (choice.options.every((o) => !o.eligible) || choice.required == 0)
            Text(
              l.invalidChoicesNoValid,
              key: Key('replace-none-${choice.key}'),
              style: theme.textTheme.bodySmall,
            ),
          for (final option in choice.options)
            LevelUpOptionCard(
              key: Key('replace-option-${choice.key}-${option.index}'),
              option: option,
              selected: picked == option.index,
              onTap: () => onPick(option.index),
            ),
          if (pickedOption != null &&
              choice.kind == LevelChoiceKind.asiOrFeat &&
              increase != null &&
              increase.needsPick) ...[
            const SizedBox(height: 8),
            Text(
              l.invalidChoicesFeatRaises(pickedOption.name, increase.amount),
              style: theme.textTheme.titleSmall,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final key in increase.options)
                  ChoiceChip(
                    key: Key('replace-ability-${choice.key}-$key'),
                    label: Text(abilityAbbreviation(l, key)),
                    selected: ability == key,
                    onSelected: (_) => onAbility(key),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
