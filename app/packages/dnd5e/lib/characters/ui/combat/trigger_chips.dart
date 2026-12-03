import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

class TriggerChips extends StatelessWidget {
  const TriggerChips({
    super.key,
    required this.triggers,
    required this.keyPrefix,
    required this.name,
    this.damage,
  });

  final List<SheetTrigger> triggers;
  final String keyPrefix;
  final String name;
  final String? damage;

  @override
  Widget build(BuildContext context) {
    if (triggers.isEmpty) return const SizedBox.shrink();
    final l = context.l5e;
    final small = Theme.of(context).textTheme.bodySmall;
    final dice = damageDiceOnly(damage);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < triggers.length; i++)
          Wrap(
            key: Key('$keyPrefix-trigger-$i'),
            spacing: 8,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Tooltip(
                message: l.triggerSource(triggers[i].source),
                child: Chip(
                  key: Key('$keyPrefix-trigger-$i-chip'),
                  avatar: const Icon(Icons.bolt, size: 18),
                  label: Text(triggers[i].whenText),
                ),
              ),
              for (final effect in triggers[i].effects)
                switch (effect.kind) {
                  TriggerEffectKind.repeatDamageDice => TextButton.icon(
                    key: Key('$keyPrefix-trigger-$i-again'),
                    onPressed: dice == null
                        ? null
                        : () => rollAndShow(context, dice, label: l.triggerRollAgainLabel(name)),
                    icon: const AppIcon(AppIcons.dice),
                    label: Text(l.triggerRollAgain),
                  ),
                  TriggerEffectKind.extraDamage when effect.dice != null => TextButton.icon(
                    key: Key('$keyPrefix-trigger-$i-extra'),
                    onPressed: () =>
                        rollAndShow(context, effect.dice!, label: l.triggerRollExtraLabel(name)),
                    icon: const AppIcon(AppIcons.dice),
                    label: Text(l.triggerRollExtra),
                  ),
                  _ => Text(effect.text, style: small),
                },
            ],
          ),
      ],
    );
  }
}
