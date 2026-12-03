import 'package:flutter/widgets.dart';

import 'class_action_runner.dart';
import 'panel_rows.dart';

class PanelContext {
  const PanelContext({
    required this.classIndex,
    required this.canEdit,
    required this.runner,
    required this.featureTitle,
    required this.listBuilder,
    this.featureInfo,
  });

  final String classIndex;
  final bool canEdit;
  final ClassActionRunner runner;
  final String Function(String feature) featureTitle;
  final Widget Function(BuildContext context, ListRow row) listBuilder;
  final Widget? Function(String feature)? featureInfo;

  Future<void> run(PanelRow row, Map<String, Object?> params) =>
      runner.runClassAction(classIndex, row, params);

  String titleOf(PanelRow row) => switch (row.feature) {
    final feature? => featureTitle(feature),
    null => (row as ActionRow).label,
  };
}
