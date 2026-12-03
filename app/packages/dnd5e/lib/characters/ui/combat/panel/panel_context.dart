import 'package:flutter/widgets.dart';

import '../../../models.dart';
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
    this.slots = const [],
    this.openItem,
    this.uses = const {},
    this.confirmConcentration,
  });

  final String classIndex;
  final bool canEdit;
  final ClassActionRunner runner;
  final String Function(String feature) featureTitle;
  final Widget Function(BuildContext context, ListRow row) listBuilder;
  final Widget? Function(String feature)? featureInfo;
  final List<SpellSlot> slots;
  final void Function(BuildContext context, ListRow row, PanelItem item)? openItem;
  final Map<String, PanelUses> uses;
  final Future<bool> Function(BuildContext context, String spell)? confirmConcentration;

  Future<bool> run(PanelRow row, Map<String, Object?> params) =>
      runner.runClassAction(classIndex, row, params);

  String titleOf(PanelRow row) => switch (row.feature) {
    final feature? => featureTitle(feature),
    null => (row as ActionRow).label,
  };
}
