import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../encounter_models.dart';

class HpTargetSelector extends StatelessWidget {
  const HpTargetSelector({
    super.key,
    required this.combatant,
    required this.entity,
    required this.toEntity,
    required this.onChanged,
  });

  final Combatant combatant;
  final CombatantEntity entity;
  final bool toEntity;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: SegmentedButton<bool>(
      key: const Key('hp-target'),
      showSelectedIcon: false,
      segments: [
        ButtonSegment(
          value: false,
          label: Text(combatant.displayName, key: const Key('hp-target-character')),
        ),
        ButtonSegment(value: true, label: Text(entity.name, key: const Key('hp-target-entity'))),
      ],
      selected: {toEntity},
      onSelectionChanged: onChanged == null ? null : (picked) => onChanged!(picked.single),
    ),
  );
}

class HpLastChange extends StatelessWidget {
  const HpLastChange({super.key, required this.description});

  final String description;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          AppIcon(AppIcons.undo, size: 16, color: tokens.boneMuted),
          const SizedBox(width: 6),
          Expanded(
            child: Text(
              description,
              key: const Key('hp-last-change'),
              style: Theme.of(context).textTheme.bodySmall?.merge(AppTypography.numeric),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
