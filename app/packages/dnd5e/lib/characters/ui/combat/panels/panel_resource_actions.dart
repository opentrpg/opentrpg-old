import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/dnd5e_l10n.dart';
import '../../../models.dart';
import '../combat_support.dart';
import 'panel_data.dart';

Future<bool> spendClassResource(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character,
  CharacterResource resource, {
  int amount = 1,
  String? success,
}) async {
  if (resource.max < unlimitedUses && remainingOf(resource) < amount) {
    showCombatMessage(context, context.l5e.combatPanelNotEnoughUses(resource.name));
    return false;
  }
  return runCombat(
    context,
    () => panelController(ref, character).spendResource(resource.id, amount: amount),
    success: success,
  );
}

Future<bool> restoreClassResource(
  BuildContext context,
  WidgetRef ref,
  CharacterDetail character,
  CharacterResource resource, {
  int amount = 1,
  String? success,
}) async {
  final n = amount > resource.used ? resource.used : amount;
  if (n <= 0) return false;
  return runCombat(
    context,
    () => panelController(ref, character).restoreResource(resource.id, amount: n),
    success: success,
  );
}
