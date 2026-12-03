import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import 'package:opentrpg_core/core/motion/pulse.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../characters/models.dart';
import '../dnd5e_routes.dart';
import '../l10n/dnd5e_l10n.dart';

class LevelUpCard extends StatelessWidget {
  const LevelUpCard({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final level = character.pendingLevelUpTo;
    final l = context.l5e;
    return ParchmentCard(
      key: const Key('level-up-card'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ReservedGold(
            reason: GoldReason.pending,
            child: PulseSeal(
              key: const Key('level-up-seal'),
              child: AppIcon(AppIcons.levelUp, size: 32, color: context.tokens.oldGold),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.levelUpCardTitle('$level'), style: theme.textTheme.titleMedium),
                Text(l.levelUpCardGranted, style: theme.textTheme.bodySmall),
              ],
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            key: const Key('level-up-open'),
            onPressed: () => context.push(Dnd5eRoutes.levelUp(character.id)),
            child: Text(l.levelUpCardOpen),
          ),
        ],
      ),
    );
  }
}
