import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../i18n/glossary.dart';
import '../../../../ui/action_type.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import 'critical_damage_roll.dart';
import 'panel_support.dart';

int sneakAttackDice(int level) => (level + 1) ~/ 2;

const roguePanel = ClassPanelSpec(actions: _actions, more: _more);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) {
  final level = panel.level;
  final dice = '${sneakAttackDice(level)}d6';
  return [
    PanelText(
      builder: (context, l) => CombatActionRow(
        icon: AppIcons.hood,
        title: featureLabel('sneak-attack'),
        original: featureOriginal('sneak-attack'),
        cost: dice,
        costKey: const Key('rogue-sneak-attack'),
        subtitle: l.rogueSneakAttackDescription,
        info: const FeatureInfoButton(index: 'sneak-attack'),
        details: [
          CriticalDamageRoll(
            expression: dice,
            label: l.rogueSneakAttackLabel,
            keyPrefix: 'rogue-sneak-attack',
          ),
        ],
      ),
    ),
    if (level >= 2)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('rogue-cunning-action'),
          icon: AppIcons.hood,
          title: featureLabel('cunning-action'),
          original: featureOriginal('cunning-action'),
          featureIndex: 'cunning-action',
          actionKind: ActionKind.bonusAction,
          text: l.rogueCunningAction,
        ),
      ),
    if (level >= 5)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('rogue-uncanny-dodge'),
          icon: AppIcons.shield,
          title: featureLabel('uncanny-dodge'),
          original: featureOriginal('uncanny-dodge'),
          featureIndex: 'uncanny-dodge',
          actionKind: ActionKind.reaction,
          text: l.rogueUncannyDodge,
        ),
      ),
  ];
}

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) => [
  if (panel.level >= 7)
    PanelText(
      builder: (context, l) => FeatureReminder(
        key: const Key('rogue-evasion'),
        icon: AppIcons.bolt,
        title: featureLabel('evasion'),
        original: featureOriginal('evasion'),
        featureIndex: 'rogue-evasion',
        text: l.rogueEvasion,
      ),
    ),
];
