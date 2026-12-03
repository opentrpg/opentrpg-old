import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import '../../../../ui/action_type.dart';
import '../combat_rows.dart';
import '../resource_row.dart' show maxPipResource;
import 'panel_context.dart';
import 'panel_rows.dart';

ActionKind? actionKindOf(PanelActionKind? kind) => switch (kind) {
  PanelActionKind.action => ActionKind.action,
  PanelActionKind.bonus => ActionKind.bonusAction,
  PanelActionKind.reaction => ActionKind.reaction,
  null => null,
};

AppIcons? blockIconOf(PanelRow row) => switch (row) {
  CounterRow(:final uses) => uses.max > maxPipResource ? AppIcons.blockCounter : AppIcons.blockUses,
  PoolRow() => AppIcons.blockAmountPool,
  DieRow() => AppIcons.blockDicePool,
  ActionRow(:final endable) => endable ? AppIcons.blockState : null,
  BoxesRow() => AppIcons.blockUses,
  StateRow() => AppIcons.blockState,
  TargetRow() => AppIcons.blockTarget,
  StoredRollsRow() => AppIcons.blockStoredRolls,
  HitPointCastRow() => AppIcons.blockHpCast,
  NoteRow() || ListRow() => null,
};

class PanelFrame extends StatelessWidget {
  const PanelFrame({
    super.key,
    required this.row,
    required this.panel,
    this.title,
    this.cost,
    this.subtitle,
    this.action,
    this.actions = const [],
    this.details = const [],
  });

  final PanelRow row;
  final PanelContext panel;
  final String? title;
  final String? cost;
  final String? subtitle;
  final Widget? action;
  final List<Widget> actions;
  final List<Widget> details;

  String? _recharge() => switch (row.resource) {
    final resource? => panel.recharge?.call(resource),
    null => null,
  };

  @override
  Widget build(BuildContext context) {
    final feature = row.feature;
    return CombatActionRow(
      icon: row.icon ?? blockIconOf(row),
      title: title ?? panel.titleOf(row),
      actionKind: actionKindOf(row.actionKind),
      cost: cost,
      costKey: Key('${row.id}-uses'),
      subtitle: subtitle ?? _recharge(),
      subtitleKey: Key('${row.id}-recharge'),
      info: feature == null ? null : panel.featureInfo?.call(feature),
      action: action,
      actions: actions,
      details: details,
    );
  }
}
