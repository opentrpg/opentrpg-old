import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_support.dart';

class DeadNotice extends StatelessWidget {
  const DeadNotice({super.key, this.onRevive});

  final VoidCallback? onRevive;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l = context.l5e;
    return StyledCard(
      key: const Key('dead-notice'),
      margin: const EdgeInsets.only(top: 4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      stripe: tokens.blood,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.vitalsDead,
                  key: const Key('dead-label'),
                  style: theme.textTheme.titleSmall?.copyWith(color: tokens.bloodText),
                ),
                Text(l.vitalsDeadNote, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          if (onRevive case final revive?) ...[
            const SizedBox(width: 8),
            FilledButton.tonal(
              key: const Key('revive'),
              style: tonalButtonStyle(context),
              onPressed: revive,
              child: Text(l.vitalsRevive),
            ),
          ],
        ],
      ),
    );
  }
}

class CombatDeadNotice extends ConsumerWidget {
  const CombatDeadNotice({super.key, required this.character, required this.isDm});

  final CharacterDetail character;
  final bool isDm;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = character;
    if (!c.isDead) return const SizedBox.shrink();
    return DeadNotice(
      onRevive: isDm
          ? () => runCombat(
              context,
              () => combatController(ref, c).revive(),
              success: context.l5e.vitalsRevived(c.name),
            )
          : null,
    );
  }
}
