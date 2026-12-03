import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../i18n/glossary.dart';
import '../../../../ui/action_type.dart';
import 'divine_smite_row.dart';
import 'lay_on_hands_row.dart';
import 'paladin_channel_divinity_row.dart';
import 'panel_support.dart';

export 'divine_smite_row.dart';
export 'lay_on_hands_row.dart';
export 'lay_on_hands_target_sheet.dart';
export 'paladin_channel_divinity_row.dart';
export 'smite_damage.dart';
export 'smite_dialog.dart';

const paladinPanel = ClassPanelSpec(actions: _actions, more: _more);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) => [
  LayOnHandsRow(panel: panel),
  PanelText(
    builder: (context, l) => FeatureReminder(
      key: const Key('paladin-divine-sense'),
      icon: AppIcons.eye,
      title: featureLabel('divine-sense'),
      original: featureOriginal('divine-sense'),
      featureIndex: 'divine-sense',
      actionKind: ActionKind.action,
      text: l.paladinDivineSense,
    ),
  ),
  DivineSmiteRow(panel: panel),
  PaladinChannelDivinityRow(panel: panel),
];

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) {
  final aura = panelInt(panel.panel.data['auraRange']);
  return [
    if (aura != null)
      PanelText(
        builder: (context, l) => FeatureReminder(
          key: const Key('paladin-aura'),
          icon: AppIcons.sun,
          title: featureLabel('aura-of-protection'),
          original: featureOriginal('aura-of-protection'),
          featureIndex: 'aura-of-protection',
          text: l.paladinAura(aura),
        ),
      ),
  ];
}
