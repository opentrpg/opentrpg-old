import 'dart:async';

import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_controller.dart';

import 'wizard_controller_base.dart';
import 'wizard_enums.dart';
import 'wizard_state.dart';
import 'wizard_state_copy.dart';
import 'wizard_state_steps.dart';
import 'wizard_state_validation.dart';

mixin WizardNavigation on WizardControllerBase {
  void goTo(int step) {
    final last = state.steps.length - 1;
    state = state.copyWith(step: step.clamp(0, last));
    if (state.currentStep == WizardStep.origin || state.currentStep == WizardStep.starterFeat) {
      unawaited(loadOrigin());
    }
    if (state.currentStep == WizardStep.equipment && state.trinketTable == null) {
      unawaited(loadTrinkets());
    }
  }

  void back() => goTo(state.step - 1);

  void markChecked() {
    final current = state.currentStep;
    if (!state.checked.contains(current)) {
      state = state.copyWith(checked: {...state.checked, current});
    }
  }

  String? next() {
    markChecked();
    final error = state.validate(state.step);
    if (error != null) return error;
    goTo(state.step + 1);
    return null;
  }

  Future<String?> advance() async {
    if (state.currentStep != WizardStep.origin && state.currentStep != WizardStep.starterFeat) {
      return next();
    }
    markChecked();
    final error = state.validate(state.step);
    if (error != null) return error;
    try {
      await saveOrigin();
    } catch (e) {
      return problemMessage(e) ?? describeCharacterError(e);
    }
    if (!ref.mounted) return null;
    goTo(state.step + 1);
    return null;
  }

  Future<void> discardDraft() async {
    final id = createdId;
    if (id == null) return;
    createdId = null;
    try {
      await characters.delete(id);
    } catch (_) {}
  }

  String? validate(int step) => state.validate(step);

  bool get isDirty {
    final s = state;
    return s.name.isNotEmpty ||
        s.raceIndex != null ||
        s.classIndex != null ||
        s.backgroundIndex != null ||
        s.equipment.isNotEmpty ||
        s.equipmentOptions.isNotEmpty ||
        s.notes.isNotEmpty ||
        s.alignment != null ||
        s.personality.values.any((v) => v.any((t) => t.isNotEmpty)) ||
        s.backgroundDetail.isNotEmpty;
  }

  void setName(String value) => state = state.copyWith(name: value);

  void setAlignment(String? value) => state = state.copyWith(alignment: value);

  void setOwner(({String? userId})? owner) => state = state.copyWith(owner: owner);

  @override
  Future<({String? userId})?> ownerToSend(WizardState s) async {
    final campaign = await ref.read(campaignDetailControllerProvider(campaignId).future);
    return campaign.myRole.isAtLeastDm ? (userId: s.owner?.userId) : s.owner;
  }

  void setNotes(String value) => state = state.copyWith(notes: value);
}
