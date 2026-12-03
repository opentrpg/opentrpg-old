import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../i18n/glossary.dart';
import 'panel_support.dart';
import 'rage_row.dart';
import 'reckless_attack_row.dart';

export 'rage_row.dart';
export 'reckless_attack_row.dart';

const barbarianPanel = ClassPanelSpec(actions: _actions, more: _more);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) => [
  RageRow(panel: panel),
  if (panel.panel.data['recklessAttack'] == true) RecklessAttackRow(panel: panel),
];

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) {
  final data = panel.panel.data;
  final brutal = panelInt(data['brutalCriticalDice']) ?? 0;
  final ac = panelInt(data['unarmoredDefenseAc']);
  return [
    if (ac != null)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('barbarian-unarmored-defense'),
          icon: AppIcons.shield,
          title: featureLabel('unarmored-defense'),
          original: featureOriginal('unarmored-defense'),
          featureIndex: 'barbarian-unarmored-defense',
          text: l.barbarianUnarmoredDefense(ac),
        ),
      ),
    if (brutal > 0)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('barbarian-brutal-critical'),
          icon: AppIcons.sword,
          title: featureLabel('brutal-critical'),
          original: featureOriginal('brutal-critical'),
          featureIndex: 'brutal-critical-1-die',
          text: l.barbarianBrutalCritical(brutal),
        ),
      ),
  ];
}
