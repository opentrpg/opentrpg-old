import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/combat_math.dart';
import '../../models.dart';
import 'combat_controller.dart';
import 'combat_support.dart';
import 'combat_undo.dart';
import 'concentration_flow.dart';
import 'hp_adjust_sheet.dart';
import 'hp_max_dialog.dart';
import 'hp_strip.dart';

mixin HpStripActions on ConsumerState<HpStrip> {
  final amount = TextEditingController(text: '1');
  late final maxTap = TapGestureRecognizer()..onTap = editMax;

  Future<void> editMax() async {
    if (!widget.canEdit) return;
    final c = widget.character;
    final current = c.overrideOf(hitPointsMaxField);
    final choice = await showDialog<HpMaxChoice>(
      context: context,
      builder: (_) => HpMaxDialog(value: c.sheet.hitPointsMax, overridden: current != null),
    );
    if (choice == null || !mounted) return;
    final l = context.l5e;
    final others = [
      for (final o in c.overrides)
        if (o.field != hitPointsMaxField) o,
    ];
    final List<CharacterOverride> overrides;
    switch (choice) {
      case HpMaxReset():
        if (current == null) return;
        overrides = others;
      case HpMaxValue(:final value):
        if (current?.value == value || (current == null && value == c.sheet.hitPointsMax)) {
          showCombatMessage(context, context.l5e.vitalsNoChanges);
          return;
        }
        overrides = [
          ...others,
          CharacterOverride(field: hitPointsMaxField, value: value, note: current?.note),
        ];
    }
    SheetSaveResult? result;
    final done = await runCombat(context, () async {
      result = await combatController(ref, c).saveSheet(SheetPatch(overrides: overrides));
    });
    if (!done || !mounted) return;
    showCombatMessage(context, switch (result) {
      PendingApproval() => l.vitalsSentToDm,
      _ when choice is HpMaxReset => l.vitalsMaxReset,
      _ => l.vitalsMaxUpdated,
    });
  }

  int? readAmount() {
    final value = int.tryParse(amount.text.trim());
    if (value == null || value < 1) {
      showCombatMessage(context, context.l5e.vitalsAmountInvalid);
      return null;
    }
    return value;
  }

  Future<void> adjust() async {
    final adjust = await showHpAdjustSheet(context);
    if (adjust == null || !mounted) return;
    await switch (adjust.kind) {
      HpAdjustKind.damage => damage(adjust.amount),
      HpAdjustKind.heal => heal(adjust.amount),
      HpAdjustKind.temporary => setTemporary(adjust.amount),
    };
  }

  Future<void> damageFromField() async {
    final amount = readAmount();
    if (amount != null) await damage(amount);
  }

  Future<void> healFromField() async {
    final amount = readAmount();
    if (amount != null) await heal(amount);
  }

  Future<void> damage(int amount) async {
    final c = widget.character;
    final l = context.l5e;
    final concentration = <String>[];
    await runUndoableCombat(
      context,
      ref,
      characterId: c.id,
      action: () async {
        final outcome = await combatController(ref, c).applyDamage(amount);
        if (!mounted) return;
        await resolveDamageOutcome(
          context,
          ref,
          outcome,
          characterId: c.id,
          report: concentration.add,
        );
      },
      describe: (_, after) => damageMessage(l, after, amount, concentration: concentration),
    );
  }

  Future<void> heal(int amount) async {
    final c = widget.character;
    final next = applyHealing(hp: c.hitPointsCurrent, max: c.sheet.hitPointsMax, amount: amount);
    final revived = c.hitPointsCurrent == 0 && next > 0;
    final l = context.l5e;
    await runUndoableCombat(
      context,
      ref,
      characterId: c.id,
      action: () => combatController(ref, c).patchCombat(
        CombatPatch(
          hitPointsCurrent: next,
          deathSaveSuccesses: revived && c.deathSaveSuccesses != 0 ? 0 : null,
          deathSaveFailures: revived && c.deathSaveFailures != 0 ? 0 : null,
        ),
      ),
      describe: (before, after) => healMessage(l, before, after),
    );
  }

  Future<void> editTemp() async {
    final c = widget.character;
    final l = context.l5e;
    final value = await promptNumber(
      context,
      title: l.vitalsTemporary,
      label: l.vitalsTemporary,
      initial: c.temporaryHitPoints,
    );
    if (value == null || !mounted) return;
    await setTemporary(value);
  }

  Future<void> setTemporary(int value) async {
    final c = widget.character;
    final l = context.l5e;
    await runUndoableCombat(
      context,
      ref,
      characterId: c.id,
      action: () => combatController(ref, c).patchCombat(CombatPatch(temporaryHitPoints: value)),
      describe: (before, after) => temporaryMessage(l, before, after),
    );
  }
}
