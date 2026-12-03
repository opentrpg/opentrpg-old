import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/app_message.dart';
import '../../activity/activity_repository.dart' show ActivityKind;
import '../../activity/activity_scope.dart';
import '../data/dice_controller.dart';
import '../domain/dice_expression.dart';
import '../domain/roll_detail.dart';
import 'dice_result_view.dart';

export '../../../core/systems/roll_context.dart';

String? rollCampaignOf(BuildContext context) =>
    context.getInheritedWidgetOfExactType<ActivityScope>()?.campaignId;

GameSystemUi rollSystemOf(BuildContext context) {
  final container = ProviderScope.containerOf(context, listen: false);
  final campaignId = rollCampaignOf(context);
  return campaignId == null
      ? container.read(defaultGameSystemUiProvider)
      : container.read(campaignSystemUiProvider(campaignId));
}

Future<DiceResult?> rollAndShow(
  BuildContext context,
  String expression, {
  String? label,
  RollContext? rollContext,
  void Function(DiceResult result)? onResult,
}) async {
  final container = ProviderScope.containerOf(context);
  final kind = rollContext?.kind ?? plainRollKind;
  final rollSystem = rollContext?.system ?? const <String, Object?>{};
  final system = rollSystemOf(context);
  final DiceResult result;
  try {
    result = DiceExpression.parse(
      expression,
      system.diceSyntax,
    ).roll(container.read(diceRandomProvider));
  } on FormatException catch (error) {
    showAppMessage(context, error.message);
    return null;
  }
  container
      .read(diceControllerProvider.notifier)
      .record(result, label: label, kind: kind, campaignId: rollCampaignOf(context));
  reportActivity(
    context,
    kind: ActivityKind.roll,
    title: label ?? expression,
    detail: RollDetail.build(
      total: result.total,
      breakdown: '${result.expression} → ${result.breakdown}',
      outcome: system.rollOutcome(result, RollContext(system: rollSystem))?.key,
    ),
  );
  onResult?.call(result);
  if (!context.mounted) return result;
  await showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    useSafeArea: true,
    builder: (_) => SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        child: DiceResultView(
          result: result,
          system: system,
          label: label,
          rollContext: RollContext(kind: kind, system: rollSystem),
        ),
      ),
    ),
  );
  return result;
}
