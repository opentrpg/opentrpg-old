import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart' show bonusSuffix;

import '../../../models.dart';
import '../../../../i18n/glossary.dart';
import '../../../../ui/action_type.dart';
import '../combat_rows.dart';
import '../combat_support.dart';
import 'critical_damage_roll.dart';
import 'monk_ki_action_row.dart';
import 'panel_support.dart';

String martialArtsDie(int level) => level >= 17
    ? 'd10'
    : level >= 11
    ? 'd8'
    : level >= 5
    ? 'd6'
    : 'd4';

int unarmoredMovement(int level) => level >= 18
    ? 30
    : level >= 14
    ? 25
    : level >= 10
    ? 20
    : level >= 6
    ? 15
    : level >= 2
    ? 10
    : 0;

const monkPanel = ClassPanelSpec(actions: _actions, more: _more);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) {
  final c = panel.character;
  final level = panel.level;
  final sheet = c.sheet;
  final ki = findResource(c, 'ki');
  final dc = 8 + sheet.proficiencyBonus + sheet.ability('wis').modifier;
  final die = martialArtsDie(level);
  final strMod = sheet.ability('str').modifier;
  final dexMod = sheet.ability('dex').modifier;
  final attackMod = strMod > dexMod ? strMod : dexMod;
  return [
    PanelText(
      builder: (context, l) => ClassResourceCountRow(
        panel: panel,
        resource: ki,
        keyPrefix: 'monk-ki',
        title: featureLabel('ki'),
        original: featureOriginal('ki'),
        label: l.monkKiPoints,
        icon: AppIcons.monk,
        minLevel: 2,
        subtitle: l.monkKiDescription(dc),
        info: const FeatureInfoButton(index: 'ki'),
        trailing: level >= 2 ? Text(l.monkKiDc(dc), key: const Key('monk-ki-dc')) : null,
      ),
    ),
    if (level >= 2) ...[
      PanelText(
        builder: (context, l) => MonkKiActionRow(
          panel: panel,
          ki: ki,
          actionKey: 'monk-flurry-of-blows',
          title: featureLabel('flurry-of-blows'),
          original: featureOriginal('flurry-of-blows'),
          icon: AppIcons.monk,
          subtitle: l.monkFlurryDescription,
          success: l.monkFlurryDone,
        ),
      ),
      PanelText(
        builder: (context, l) => MonkKiActionRow(
          panel: panel,
          ki: ki,
          actionKey: 'monk-patient-defense',
          title: featureLabel('patient-defense'),
          original: featureOriginal('patient-defense'),
          icon: AppIcons.shield,
          subtitle: l.monkPatientDescription,
          success: l.monkPatientDone,
        ),
      ),
      PanelText(
        builder: (context, l) => MonkKiActionRow(
          panel: panel,
          ki: ki,
          actionKey: 'monk-step-of-the-wind',
          title: featureLabel('step-of-the-wind'),
          original: featureOriginal('step-of-the-wind'),
          icon: AppIcons.bolt,
          subtitle: l.monkStepDescription,
          success: l.monkStepDone,
        ),
      ),
    ],
    PanelText(
      builder: (context, l) => CombatActionRow(
        icon: AppIcons.monk,
        title: featureLabel('martial-arts'),
        original: featureOriginal('martial-arts'),
        cost: die,
        subtitle: l.monkMartialArtsDescription,
        info: const FeatureInfoButton(index: 'martial-arts'),
        details: [
          PanelFact(key: const Key('monk-martial-arts'), label: l.monkMartialArtsDie, value: die),
          CriticalDamageRoll(
            expression: '1$die${bonusSuffix(attackMod)}',
            label: l.monkMartialArtsLabel,
            keyPrefix: 'monk-martial-arts',
          ),
        ],
      ),
    ),
    if (level >= 5)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('monk-stunning-strike'),
          icon: AppIcons.bolt,
          title: featureLabel('stunning-strike'),
          original: featureOriginal('stunning-strike'),
          featureIndex: 'stunning-strike',
          text: l.monkStunningStrike,
        ),
      ),
    if (level >= 3)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('monk-deflect-missiles'),
          icon: AppIcons.shield,
          title: featureLabel('deflect-missiles'),
          original: featureOriginal('deflect-missiles'),
          featureIndex: 'deflect-missiles',
          actionKind: ActionKind.reaction,
          text: l.monkDeflectMissiles(level),
        ),
      ),
    if (level >= 4)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('monk-slow-fall'),
          icon: AppIcons.bolt,
          title: featureLabel('slow-fall'),
          original: featureOriginal('slow-fall'),
          featureIndex: 'slow-fall',
          actionKind: ActionKind.reaction,
          text: l.monkSlowFall(5 * level),
        ),
      ),
  ];
}

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) {
  final movement = unarmoredMovement(panel.level);
  return [
    if (movement > 0)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('monk-movement'),
          icon: AppIcons.bolt,
          title: featureLabel('unarmored-movement'),
          original: featureOriginal('unarmored-movement'),
          featureIndex: 'unarmored-movement-1',
          text: l.monkUnarmoredMovement(movement),
        ),
      ),
  ];
}
