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
    this.preparedCount,
    this.slots = const [],
    this.openItem,
    this.uses = const {},
    this.confirmConcentration,
    this.hitPoints,
    this.restoreFor,
    this.recharge,
    this.pickTarget,
    this.castSpells = const [],
  });

  final String classIndex;
  final bool canEdit;
  final ClassActionRunner runner;
  final String Function(String feature) featureTitle;
  final Widget? Function(String feature)? featureInfo;
  final Widget? Function(String spell)? spellInfo;
  final int? preparedMax;
  final int? preparedCount;
  final List<SpellSlot> slots;
  final void Function(BuildContext context, ListRow row, PanelItem item)? openItem;
  final Map<String, PanelUses> uses;
  final Future<bool> Function(BuildContext context, String spell)? confirmConcentration;
  final int? hitPoints;
  final Future<void> Function(BuildContext context)? Function(String resource)? restoreFor;
  final String? Function(String resource)? recharge;
  final Future<String?> Function(BuildContext context, String title)? pickTarget;
  final List<({String name, int level})> castSpells;

  Future<List<PanelEffectResult>?> runForResults(PanelRow row, Map<String, Object?> params) =>
      runner.runClassAction(classIndex, row, params);

  Future<bool> run(PanelRow row, Map<String, Object?> params) async =>
      await runForResults(row, params) != null;

  String titleOf(PanelRow row) => switch (row.feature) {
    final feature? => featureTitle(feature),
    null => labelOf(row) ?? row.id,
  };
}
