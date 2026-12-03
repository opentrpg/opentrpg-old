import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../encounter_models.dart';
import 'attitude_controls.dart';
import 'combatant_sheet.dart';
import 'hp_block.dart';

class EncounterDock extends StatelessWidget {
  const EncounterDock({
    super.key,
    required this.campaignId,
    required this.picked,
    required this.onClose,
    required this.onRemove,
  });

  final String campaignId;
  final List<Combatant> picked;
  final VoidCallback onClose;
  final ValueChanged<Combatant> onRemove;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final close = IconButton(
      key: const Key('encounter-dock-close'),
      tooltip: l.encounterCloseSheet,
      onPressed: onClose,
      icon: const Icon(Icons.close),
    );
    if (picked.length == 1) {
      final c = picked.single;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CombatantSheetHeader(
            combatant: c,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OfflineAware(
                  builder: (context, canWrite) => IconButton(
                    key: Key('combatant-remove-${c.id}'),
                    tooltip: l.encounterRemoveTitle,
                    onPressed: canWrite ? () => onRemove(c) : null,
                    icon: const Icon(Icons.person_remove_outlined),
                  ),
                ),
                close,
              ],
            ),
          ),
          Expanded(
            child: CombatantSheetBody(
              campaignId: campaignId,
              combatant: c,
              attitude: AttitudeSelector(campaignId: campaignId, combatant: c),
            ),
          ),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  l.encounterCombatantsCount(picked.length),
                  key: const Key('multi-selection-names'),
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              close,
            ],
          ),
        ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 24),
            children: [
              for (final c in picked)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(c.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Text(
                        [
                          '${c.hitPointsCurrent}/${c.hitPointsMax}',
                          if (c.temporaryHitPoints > 0) '+${c.temporaryHitPoints}',
                        ].join(' '),
                        key: Key('multi-hp-${c.id}'),
                        style: Theme.of(context).textTheme.bodyMedium
                            ?.merge(AppTypography.numeric)
                            .copyWith(
                              color: CombatantHpBar.isLow(c) ? context.tokens.bloodText : null,
                            ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 12),
              StyledCard(
                margin: EdgeInsets.zero,
                padding: const EdgeInsets.all(12),
                child: HitPointsChangeCard(
                  key: ValueKey('hp-card-${picked.map((c) => c.id).join()}'),
                  campaignId: campaignId,
                  combatants: picked,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
