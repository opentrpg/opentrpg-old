import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/combat_math.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_support.dart';
import '../../../dice/d20_rolls.dart';

class DeathSavesStrip extends ConsumerWidget {
  const DeathSavesStrip({super.key, required this.character, required this.canEdit});

  final CharacterDetail character;
  final bool canEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = character;
    final toDie = c.sheet.deathSaveFailuresToDie;
    final theme = Theme.of(context);
    final l = context.l5e;

    Widget row(String label, String keyPrefix, int count, Color color, bool success) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(width: 44, child: Text(label, style: theme.textTheme.labelSmall)),
        for (var i = 0; i < (success ? 3 : toDie); i++)
          InkResponse(
            key: Key('$keyPrefix-$i'),
            radius: 14,
            onTap: canEdit
                ? () => runCombat(
                    context,
                    () => combatController(ref, c).patchCombat(
                      success
                          ? CombatPatch(deathSaveSuccesses: toggleDeathSave(count, i))
                          : CombatPatch(deathSaveFailures: toggleDeathSave(count, i)),
                    ),
                  )
                : null,
            child: SizedBox(
              width: 24,
              height: 22,
              child: Center(
                child: UseMarkers(total: 1, spent: i < count ? 1 : 0, color: color, tally: true),
              ),
            ),
          ),
      ],
    );

    return SingleChildScrollView(
      key: const Key('death-saves'),
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              row(
                l.vitalsDeathSuccesses,
                'death-success',
                c.deathSaveSuccesses,
                context.tokens.moss,
                true,
              ),
              row(
                l.vitalsDeathFailures,
                'death-failure',
                c.deathSaveFailures,
                context.tokens.blood,
                false,
              ),
            ],
          ),
          const SizedBox(width: 8),
          FilledButton.tonalIcon(
            key: const Key('roll-death-save'),
            style: tonalButtonStyle(context).merge(
              FilledButton.styleFrom(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            onPressed: () => _roll(context, ref, c),
            icon: const AppIcon(AppIcons.dice),
            label: Text(l.vitalsDeathRoll),
          ),
        ],
      ),
    );
  }

  Future<void> _roll(BuildContext context, WidgetRef ref, CharacterDetail c) async {
    Future<void>? applying;
    await rollAndShow(
      context,
      '1d20',
      label: context.l5e.vitalsDeathSaveLabel,
      rollContext: const RollContext(kind: Dnd5eRollKind.deathSave),
      onResult: (result) {
        final natural = naturalD20(result);
        if (!canEdit || natural == null) return;
        final outcome = applyDeathSaveRoll(
          l: context.l5e,
          natural: natural,
          successes: c.deathSaveSuccesses,
          failures: c.deathSaveFailures,
          failuresToDie: c.sheet.deathSaveFailuresToDie,
        );
        final controller = combatController(ref, c);
        applying = runCombat(
          context,
          () => controller.patchCombat(
            CombatPatch(
              hitPointsCurrent: outcome.revived ? 1 : null,
              deathSaveSuccesses: outcome.successes,
              deathSaveFailures: outcome.failures,
            ),
          ),
          success: outcome.message,
        );
      },
    );
    await applying;
  }
}
