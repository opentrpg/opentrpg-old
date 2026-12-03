import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../../ui/action_type.dart';
import '../../../dnd5e_characters_controller.dart';
import '../../../domain/combat_math.dart';
import '../../../models.dart';
import '../combat_support.dart';
import 'panel_support.dart';

int fighterAttacks(int level) => level >= 20
    ? 4
    : level >= 11
    ? 3
    : level >= 5
    ? 2
    : 1;

const fighterPanel = ClassPanelSpec(actions: _actions);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) {
  final level = panel.level;
  final attacks = fighterAttacks(level);
  return [
    PanelText(
      builder: (context, l) => ClassResourceActionRow(
        panel: panel,
        resourceKey: 'second-wind',
        title: featureLabel('second-wind'),
        original: featureOriginal('second-wind'),
        featureIndex: 'second-wind',
        actionKind: ActionKind.bonusAction,
        actionKey: 'fighter-second-wind',
        buttonLabel: l.fighterSecondWindButton(level),
        icon: AppIcons.heart,
        onUse: (context, ref, resource) => _secondWind(context, panel, resource),
        description: l.fighterSecondWindDescription,
      ),
    ),
    PanelText(
      builder: (context, l) => ClassResourceActionRow(
        panel: panel,
        resourceKey: 'action-surge',
        title: featureLabel('action-surge'),
        original: featureOriginal('action-surge'),
        featureIndex: 'action-surge-1-use',
        actionKey: 'fighter-action-surge',
        buttonLabel: l.fighterUse,
        icon: AppIcons.bolt,
        minLevel: 2,
        success: l.fighterActionSurgeDone,
        description: l.fighterActionSurgeDescription,
      ),
    ),
    PanelText(
      builder: (context, l) => ClassResourceActionRow(
        panel: panel,
        resourceKey: 'indomitable',
        title: featureLabel('indomitable'),
        original: featureOriginal('indomitable'),
        featureIndex: 'indomitable-1-use',
        actionKey: 'fighter-indomitable',
        buttonLabel: l.fighterIndomitableButton,
        icon: AppIcons.dice,
        minLevel: 9,
        success: l.fighterIndomitableDone,
        description: l.fighterIndomitableDescription,
      ),
    ),
    if (attacks > 1)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('fighter-extra-attack'),
          icon: AppIcons.sword,
          title: featureLabel('extra-attack'),
          original: featureOriginal('extra-attack'),
          featureIndex: 'extra-attack-1',
          text: l.fighterExtraAttack(attacks),
        ),
      ),
  ];
}

Future<void> _secondWind(
  BuildContext context,
  ClassPanelContext panel,
  CharacterResource resource,
) async {
  final l = context.l5e;
  final container = ProviderScope.containerOf(context, listen: false);
  final c = panel.character;
  if (remainingOf(resource) <= 0) {
    showCombatMessage(context, l.fighterSecondWindNoUses);
    return;
  }
  final roll = DiceExpression.parse('1d10+${panel.level}').roll(container.read(diceRandomProvider));
  var healed = 0;
  final done = await runCombat(context, () async {
    final controller = container.read(dnd5eCharacterControllerProvider(c.id).notifier);
    await controller.spendResource(resource.id);
    final current = container.read(characterControllerProvider(c.id)).value ?? c;
    final next = applyHealing(
      hp: current.hitPointsCurrent,
      max: current.sheet.hitPointsMax,
      amount: roll.total,
    );
    healed = next - current.hitPointsCurrent;
    final revived = current.hitPointsCurrent == 0 && next > 0;
    await controller.patchCombat(
      CombatPatch(
        hitPointsCurrent: next,
        deathSaveSuccesses: revived && current.deathSaveSuccesses != 0 ? 0 : null,
        deathSaveFailures: revived && current.deathSaveFailures != 0 ? 0 : null,
      ),
    );
  });
  if (!done) return;
  container.read(diceControllerProvider.notifier).record(roll, label: l.fighterSecondWindLabel);
  if (context.mounted) {
    showCombatMessage(context, l.fighterSecondWindResult(roll.total, roll.breakdown, healed));
  }
}
