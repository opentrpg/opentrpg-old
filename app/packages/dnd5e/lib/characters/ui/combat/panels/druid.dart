import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'natural_recovery_row.dart';
import 'panel_support.dart';
import 'wild_shape_row.dart';

export 'natural_recovery_row.dart';
export 'wild_shape_forms.dart';
export 'wild_shape_row.dart';
export 'wild_shape_rules.dart';

const druidPanel = ClassPanelSpec(actions: _actions, more: _more);

List<Widget> _actions(ClassPanelContext panel, WidgetRef ref) => [WildShapeRow(panel: panel)];

List<Widget> _more(ClassPanelContext panel, WidgetRef ref) => [
  if (panelMap(panel.panel.data['naturalRecovery']).isNotEmpty)
    NaturalRecoveryRow(key: const Key('druid-natural-recovery-card'), panel: panel),
];
