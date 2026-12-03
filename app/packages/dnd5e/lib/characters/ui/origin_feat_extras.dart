import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/character_wizard_controller.dart' show OriginAnswer;
import '../domain/character_format.dart' show abilityAbbreviation;
import '../models.dart';

class OriginFeatExtras extends StatelessWidget {
  const OriginFeatExtras({
    super.key,
    required this.feat,
    required this.answer,
    required this.onFeatAbility,
    this.onRemovedSave,
  });

  final LevelUpOption feat;
  final OriginAnswer answer;
  final ValueChanged<String> onFeatAbility;
  final ValueChanged<String>? onRemovedSave;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final increase = feat.abilityIncrease;
    final remove = feat.removeSavingThrows;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (increase != null && increase.needsPick) ...[
          const SizedBox(height: 8),
          Text(
            l.originChoicesFeatRaises(feat.name, increase.amount),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final ability in increase.options)
                ChoiceChip(
                  key: Key('origin-feat-ability-$ability'),
                  label: Text(abilityAbbreviation(l, ability)),
                  selected: answer.ability == ability,
                  onSelected: (_) => onFeatAbility(ability),
                ),
            ],
          ),
        ],
        if (remove != null && remove.asks && onRemovedSave != null) ...[
          const SizedBox(height: 8),
          Text(
            l.originChoicesRemovedSaves(feat.name, remove.choose),
            key: const Key('origin-removed-saves-title'),
            style: theme.textTheme.titleSmall,
          ),
          const SizedBox(height: 4),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final ability in remove.from.isEmpty ? abilityKeys : remove.from)
                FilterChip(
                  key: Key('origin-removed-save-$ability'),
                  label: Text(abilityAbbreviation(l, ability)),
                  selected: answer.removedSavingThrows.contains(ability),
                  onSelected: (_) => onRemovedSave!(ability),
                ),
            ],
          ),
        ],
        if (feat.skillChoicesDelta != 0)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              feat.skillChoicesDelta < 0
                  ? l.originChoicesSkillsFewer(feat.name, -feat.skillChoicesDelta)
                  : l.originChoicesSkillsMore(feat.name, feat.skillChoicesDelta),
              key: const Key('origin-skill-delta'),
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
            ),
          ),
      ],
    );
  }
}
