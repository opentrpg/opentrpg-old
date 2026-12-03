import 'package:flutter/foundation.dart' show mapEquals;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/motion/rest_celebration.dart';
import 'package:opentrpg_core/features/campaigns/ui/confirm_dialog.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../dnd5e_characters_controller.dart';
import '../../dnd5e_characters_repository.dart';
import '../../models.dart';
import 'combat_errors.dart';
import 'combat_support.dart';
import 'recovery_reminder.dart';
import 'rest_section.dart';
import '../../domain/rest_descriptions.dart';

import 'package:opentrpg_core/core/systems/game_system_ui.dart';

export 'hit_dice_picker.dart';
export 'rest_request_sheet.dart';
export 'short_rest_dialog.dart';

mixin RestActions on ConsumerState<RestSection> {
  CharacterDetail get character => widget.character;

  Dnd5eCharacterController get controller =>
      ref.read(dnd5eCharacterControllerProvider(character.id).notifier);

  CharacterController get core => ref.read(characterControllerProvider(character.id).notifier);

  Future<void> shortRest() async {
    final l = context.l5e;
    final answer = await showDialog<ShortRestAnswer>(
      context: context,
      builder: (_) => ShortRestDialog(character: character),
    );
    if (answer == null || !mounted) return;
    await runCombat(
      context,
      () => controller.shortRest(hitDice: answer.hitDice, entityHitDice: answer.entityHitDice),
      success: l.restShortDone,
    );
  }

  Future<void> longRest() async {
    final l = context.l5e;
    final sheet = character.sheet;
    final source = sheet.hitDiceRecoverySource;
    final confirmed = await confirmAction(
      context,
      title: l.restLongTitle,
      message: l.restLongMessage(
        !sheet.recoversAllHitDice
            ? 'plain'
            : source == null || source.isEmpty
            ? 'all'
            : 'source',
        source ?? '',
      ),
      confirmLabel: l.restConfirm,
    );
    if (!confirmed || !mounted) return;
    await runCombat(context, () => controller.longRest(), success: l.restLongDone);
  }

  Future<List<LevelUpChoice>?> _replacementChoices(String kind) async {
    try {
      return await ref.read(dnd5eCharactersRepositoryProvider).restReplacements(character.id, kind);
    } on Object catch (error) {
      if (mounted) showCombatMessage(context, describeCombatError(error));
      return null;
    }
  }

  Future<RestRequestAnswer?> _requestSheet(String kind, List<LevelUpChoice> choices) =>
      showModalBottomSheet<RestRequestAnswer>(
        context: context,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => RestRequestSheet(character: character, kind: kind, choices: choices),
      );

  Map<String, Object?> _payload(RestRequestAnswer answer, {bool hitDice = true}) => {
    if (hitDice) 'hitDice': answer.hitDice,
    if (answer.replacements.isNotEmpty) 'replacements': answer.replacements,
    'entityHitDice': ?answer.entityHitDice,
  };

  Future<void> requestShort() async {
    final l = context.l5e;
    final choices = await _replacementChoices(Dnd5eRest.short);
    if (choices == null || !mounted) return;
    final answer = await _requestSheet(Dnd5eRest.short, choices);
    if (answer == null || !mounted) return;
    await runCombat(
      context,
      () => core.requestRest(Dnd5eRest.short, payload: _payload(answer)),
      success: l.restRequestShortSent,
    );
  }

  Future<void> requestLong() async {
    final l = context.l5e;
    final choices = await _replacementChoices(Dnd5eRest.long);
    if (choices == null || !mounted) return;
    if (choices.isNotEmpty) {
      final answer = await _requestSheet(Dnd5eRest.long, choices);
      if (answer == null || !mounted) return;
      await runCombat(
        context,
        () => core.requestRest(Dnd5eRest.long, payload: _payload(answer, hitDice: false)),
        success: l.restRequestLongSent,
      );
      return;
    }
    final confirmed = await confirmAction(
      context,
      title: l.restRequestLongTitle,
      message: l.restRequestLongMessage(character.sheet.recoversAllHitDice ? 'all' : 'half'),
      confirmLabel: l.restRequestConfirm,
    );
    if (!confirmed || !mounted) return;
    await runCombat(
      context,
      () => core.requestRest(Dnd5eRest.long),
      success: l.restRequestLongSent,
    );
  }

  Future<void> cancelRequest() async {
    final l = context.l5e;
    cancelling = true;
    try {
      await runCombat(context, () => core.cancelRestRequest(), success: l.restRequestCancelled);
    } finally {
      cancelling = false;
    }
  }

  bool cancelling = false;

  void onCharacterChanged(AsyncValue<CharacterDetail>? previous, AsyncValue<CharacterDetail> next) {
    final before = previous?.value;
    final after = next.value;
    if (before == null || after == null || next.isLoading) return;
    if (before.pendingRest == null || after.pendingRest != null || cancelling) return;
    final changed =
        before.hitPointsCurrent != after.hitPointsCurrent ||
        before.exhaustionLevel != after.exhaustionLevel ||
        !mapEquals(before.hitDiceUsed, after.hitDiceUsed);
    final kind = before.pendingRest!.kind;
    final option = restOptionOf(dnd5eRestOptions(context.l5e), kind);
    if (changed && option != null) showRestCelebration(context, option);
    if (changed && kind != Dnd5eRest.long && showRecoveryReminder(context, ref, after)) {
      return;
    }
    final l = context.l5e;
    showCombatMessage(context, changed ? l.restApproved : l.restNoLongerPending);
  }
}
