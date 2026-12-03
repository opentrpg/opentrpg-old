import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'combatant_avatar.dart';
import 'combatant_labels.dart';

class AttitudeLine extends StatelessWidget {
  const AttitudeLine({super.key, required this.combatant});

  final Combatant combatant;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l = context.l5e;
    final c = combatant;
    if (c.isDown) {
      return Row(
        children: [
          AppIcon(AppIcons.skull, size: 14, color: tokens.bloodText),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              '${downLabel(l, c)} · ${kindLabel(l, c)}',
              key: Key('combatant-down-${c.id}'),
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.bloodText),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }
    if (c.initiative == null && c.isCharacter && !c.isNpc) {
      return ReservedGold(
        reason: GoldReason.pending,
        child: Text(
          l.combatantWaitingRoll,
          key: Key('combatant-waiting-${c.id}'),
          style: theme.textTheme.bodySmall?.copyWith(color: tokens.oldGold),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      );
    }
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: attitudeLabel(l, c.attitude),
            style: TextStyle(
              color: attitudeTextColor(context, c.attitude),
              fontWeight: FontWeight.w600,
            ),
          ),
          TextSpan(text: ' · ${kindLabel(l, c)}'),
        ],
      ),
      key: Key('combatant-attitude-${c.id}'),
      style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class InitiativeBox extends StatelessWidget {
  const InitiativeBox({super.key, required this.combatant, required this.onTap});

  final Combatant combatant;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final value = combatant.initiative;
    final box = Tooltip(
      message: context.l5e.combatantInitiativeChange,
      child: InkWell(
        key: Key('combatant-initiative-${combatant.id}'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          width: 40,
          height: 48,
          child: Center(
            child: Text(
              value?.toString() ?? '—',
              key: value == null ? Key('combatant-initiative-missing-${combatant.id}') : null,
              style: theme.textTheme.titleMedium
                  ?.merge(AppTypography.numeric)
                  .copyWith(color: value == null ? tokens.oldGold : tokens.bone),
            ),
          ),
        ),
      ),
    );
    return value == null ? ReservedGold(reason: GoldReason.pending, child: box) : box;
  }
}
