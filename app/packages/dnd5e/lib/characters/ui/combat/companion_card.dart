import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/beast_models.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'companion_card_actions.dart';
import 'companion_facts.dart';
import 'companion_growth.dart';
import 'companion_hp_tracker.dart';

class CompanionCard extends ConsumerStatefulWidget {
  const CompanionCard({
    super.key,
    required this.character,
    required this.companion,
    required this.canEdit,
    this.isDm = false,
  });

  final CharacterDetail character;
  final CharacterCompanion companion;
  final bool canEdit;
  final bool isDm;

  @override
  ConsumerState<CompanionCard> createState() => _CompanionCardState();
}

class _CompanionCardState extends ConsumerState<CompanionCard> with CompanionCardActions {
  @override
  void dispose() {
    amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final p = widget.companion;
    return CombatCard(
      title: l.companionCardTitle(p.name),
      trailing: widget.canEdit
          ? PopupMenuButton<CompanionAction>(
              key: const Key('companion-menu'),
              tooltip: l.companionOptions,
              onSelected: menu,
              itemBuilder: (_) => [
                PopupMenuItem(value: CompanionAction.rename, child: Text(l.companionRename)),
                if (widget.character.companionFeature != null)
                  PopupMenuItem(
                    value: CompanionAction.change,
                    child: Text(
                      p.type == 'beast' ? l.companionChangeBeast : l.companionChangeCreature,
                    ),
                  ),
                if (canRemove)
                  PopupMenuItem(value: CompanionAction.remove, child: Text(l.companionRemoveTitle)),
              ],
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            [
              p.beastName,
              if (p.size.isNotEmpty) companionSizeLabel(l, p.size),
              l.companionCr(p.challengeRatingText),
              if (p.speeds.isNotEmpty) formatBeastSpeeds(context.l5e, p.speeds, p.speedTags),
            ].join(' · '),
            key: const Key('companion-beast'),
            style: theme.textTheme.bodySmall,
          ),
          if (p.beastMissing)
            Text(
              l.companionBeastMissing,
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
            ),
          CompanionGrowth(
            character: widget.character,
            companion: p,
            companionId: companionId,
            canEdit: widget.canEdit,
          ),
          CompanionHpTracker(companion: p, amount: amount, canEdit: widget.canEdit, onTrack: track),
          CompanionFacts(companion: p),
        ],
      ),
    );
  }
}
