import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';

import '../../../../i18n/glossary.dart';
import '../../../../l10n/dnd5e_l10n.dart';
import '../../../models.dart';
import '../combat_errors.dart';
import '../panel/class_action_runner.dart';
import '../panel/panel_rows.dart';
import 'lay_on_hands_target_sheet.dart';
import 'panel_support.dart';

const poolTargetParam = 'targetCharacterId';

const _silentKinds = {'state', 'concentrate', 'heal'};

class ControllerClassActionRunner implements ClassActionRunner {
  const ControllerClassActionRunner({
    required this.context,
    required this.ref,
    required this.character,
  });

  final BuildContext context;
  final WidgetRef ref;
  final CharacterDetail character;

  @override
  Future<bool> runClassAction(String classIndex, PanelRow row, Map<String, Object?> params) async {
    final title = _titleOf(row);
    final roll = _roll(row, params);
    var sent = roll == null ? params : {...params, 'value': roll.total};
    if (row is PoolRow && params['target'] == PanelTarget.other.name) {
      final target = await _pickTarget();
      if (target == null || !context.mounted) return false;
      sent = {...sent, poolTargetParam: target};
    }
    var results = const <PanelEffectResult>[];
    final done = await runCombat(context, () async {
      results = await panelController(
        ref,
        character,
      ).runClassAction(classIndex, row.id, sent, title: title);
    });
    if (done && context.mounted) _announce(results);
    if (done && roll != null) ref.read(diceControllerProvider.notifier).record(roll, label: title);
    return done;
  }

  void _announce(List<PanelEffectResult> results) {
    final l = context.l5e;
    final lines = [
      for (final r in results.where((r) => !_silentKinds.contains(r.kind)))
        if (r.text != null && r.text!.isNotEmpty)
          r.text!
        else if (r.success != null)
          r.success! ? l.panelResultSuccess : l.panelResultFailure,
    ];
    if (lines.isNotEmpty) showCombatMessage(context, lines.join('\n'));
  }

  DiceResult? _roll(PanelRow row, Map<String, Object?> params) {
    if (row is! ActionRow || params['end'] == true) return null;
    final expr = row.effects.where((e) => e.needsRolledValue).firstOrNull?.expr;
    if (expr == null) return null;
    return DiceExpression.parse(expr).roll(ref.read(diceRandomProvider));
  }

  String _titleOf(PanelRow row) => switch (row.feature) {
    final feature? => featureLabel(feature),
    null => (row as ActionRow).label,
  };

  Future<String?> _pickTarget() => showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) =>
        LayOnHandsTargetSheet(campaignId: character.campaignId, ownId: character.id, pickIds: true),
  );
}
