import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/dice/ui/dice_sheet.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_support.dart';
import 'resource_spend_dialog.dart';

class ResourceActions {
  const ResourceActions({
    required this.ref,
    required this.character,
    required this.resource,
    required this.canRestore,
  });

  final WidgetRef ref;
  final CharacterDetail character;
  final CharacterResource resource;
  final bool canRestore;

  Future<void> spend(BuildContext context, [int amount = 1]) async {
    if (resource.used + amount > resource.max) {
      showCombatMessage(context, context.l5e.resourcesNoUses(resource.name));
      return;
    }
    await runCombat(
      context,
      () => combatController(ref, character).spendResource(resource.id, amount: amount),
    );
  }

  Future<void> restore(BuildContext context, [int amount = 1]) async {
    if (resource.used <= 0) return;
    final n = amount > resource.used ? resource.used : amount;
    await runCombat(
      context,
      () => combatController(ref, character).restoreResource(resource.id, amount: n),
    );
  }

  Future<void> spendAndRoll(BuildContext context, String dice) async {
    if (resource.used >= resource.max) {
      showCombatMessage(context, context.l5e.resourcesNoUses(resource.name));
      return;
    }
    final spent = await runCombat(
      context,
      () => combatController(ref, character).spendResource(resource.id, amount: 1),
    );
    if (!spent || !context.mounted) return;
    await rollAndShow(context, dice, label: resource.name);
  }

  Future<void> spendVariable(BuildContext context, ResourceSpend rule) async {
    final l = context.l5e;
    final remaining = resource.max - resource.used;
    final cap = rule.max < remaining ? rule.max : remaining;
    if (cap < 1) {
      showCombatMessage(context, l.resourcesNoUses(resource.name));
      return;
    }
    final choice = await showResourceSpendDialog(context, resource: resource, max: cap);
    if (choice == null || !context.mounted) return;
    if (!choice.hit) {
      showCombatMessage(context, l.resourcesMissKept(resource.name));
      return;
    }
    final spent = await runCombat(
      context,
      () => combatController(ref, character).spendResource(resource.id, amount: choice.amount),
    );
    if (!spent || !context.mounted) return;
    await rollAndShow(context, resource.dice ?? '${choice.amount}', label: resource.name);
  }

  Future<void> rechargeRoll(BuildContext context, RechargeRoll roll) async {
    final l = context.l5e;
    final value = await promptNumber(
      context,
      title: l.resourcesRechargeTitle(resource.name),
      label: l.resourcesRechargeLabel(roll.dice, roll.min),
      initial: 1,
      min: 1,
      max: roll.faces,
    );
    if (value == null || !context.mounted) return;
    var recharged = false;
    final done = await runCombat(
      context,
      () async =>
          recharged = await combatController(ref, character).rechargeRoll(resource.id, value),
    );
    if (done && context.mounted) {
      showCombatMessage(
        context,
        recharged ? l.resourcesRecharged(resource.name) : l.resourcesNotRecharged(resource.name),
      );
    }
  }

  Future<void> editPool(BuildContext context) async {
    final l = context.l5e;
    final remaining = resource.max - resource.used;
    final value = await promptNumber(
      context,
      title: resource.name,
      label: l.resourcesPointsLeft,
      initial: remaining,
      max: canRestore ? resource.max : remaining,
    );
    if (value == null || value == remaining || !context.mounted) return;
    if (value < remaining) {
      await spend(context, remaining - value);
    } else if (canRestore) {
      await restore(context, value - remaining);
    }
  }
}
