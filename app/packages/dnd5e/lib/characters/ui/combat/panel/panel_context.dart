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
    this.featureInfo,
    this.spellInfo,
    this.preparedMax,
    this.slots = const [],
    this.openItem,
    this.uses = const {},
    this.confirmConcentration,
  });

  final String classIndex;
  final bool canEdit;
  final ClassActionRunner runner;
  final String Function(String feature) featureTitle;
  final Widget? Function(String feature)? featureInfo;
  final Widget? Function(String spell)? spellInfo;
  final int? preparedMax;
  final List<SpellSlot> slots;
  final void Function(BuildContext context, ListRow row, PanelItem item)? openItem;
  final Map<String, PanelUses> uses;
  final Future<bool> Function(BuildContext context, String spell)? confirmConcentration;

  Future<List<PanelEffectResult>?> runForResults(PanelRow row, Map<String, Object?> params) =>
      runner.runClassAction(classIndex, row, params);

  Future<bool> run(PanelRow row, Map<String, Object?> params) async =>
      await runForResults(row, params) != null;

  String titleOf(PanelRow row) => switch (row.feature) {
    final feature? => featureTitle(feature),
    null => (row as ActionRow).label,
  };
}
