import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_controller.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';
import 'package:opentrpg_core/features/items/data/inventory_repository.dart';
import 'package:opentrpg_core/features/items/data/models.dart' show ItemOverrides;

import '../dnd5e_characters_repository.dart';
import '../domain/device_l10n.dart';
import '../domain/hp_mode_patch.dart';
import '../models.dart' show HpMode, Saved;
import 'wizard/wizard_ability_actions.dart';
import 'wizard/wizard_background_actions.dart';
import 'wizard/wizard_controller_base.dart';
import 'wizard/wizard_equipment_actions.dart';
import 'wizard/wizard_navigation.dart';
import 'wizard/wizard_origin_actions.dart';
import 'wizard/wizard_race_class_actions.dart';
import 'wizard/wizard_spell_actions.dart';
import 'wizard/wizard_state.dart';
import 'wizard/wizard_state_copy.dart';
import 'wizard/wizard_state_equipment_lines.dart';
import 'wizard/wizard_state_languages.dart';
import 'wizard/wizard_state_patch.dart';
import 'wizard/wizard_state_scores.dart';
import 'wizard/wizard_state_steps.dart';
import 'wizard/wizard_state_validation.dart';
import 'wizard/wizard_support.dart';

export 'wizard/wizard_ability_actions.dart';
export 'wizard/wizard_background_actions.dart';
export 'wizard/wizard_controller_base.dart';
export 'wizard/wizard_enums.dart';
export 'wizard/wizard_equipment_actions.dart';
export 'wizard/wizard_navigation.dart';
export 'wizard/wizard_origin_actions.dart';
export 'wizard/wizard_race_class_actions.dart';
export 'wizard/wizard_spell_actions.dart';
export 'wizard/wizard_state.dart';
export 'wizard/wizard_state_copy.dart';
export 'wizard/wizard_state_equipment.dart';
export 'wizard/wizard_state_equipment_lines.dart';
export 'wizard/wizard_state_languages.dart';
export 'wizard/wizard_state_origin.dart';
export 'wizard/wizard_state_origin_errors.dart';
export 'wizard/wizard_state_patch.dart';
export 'wizard/wizard_state_personality.dart';
export 'wizard/wizard_state_scores.dart';
export 'wizard/wizard_state_spells.dart';
export 'wizard/wizard_state_steps.dart';
export 'wizard/wizard_state_validation.dart';
export 'wizard/wizard_support.dart';

class CharacterWizardController extends Notifier<WizardState>
    with
        WizardControllerBase,
        WizardNavigation,
        WizardRaceClassActions,
        WizardAbilityActions,
        WizardBackgroundActions,
        WizardEquipmentActions,
        WizardSpellActions,
        WizardOriginActions {
  CharacterWizardController(this.args);

  @override
  final WizardArgs args;

  @override
  WizardState build() {
    ref.listen(campaignDetailControllerProvider(campaignId), (_, _) {});
    unawaited(Future.microtask(_loadRules));
    unawaited(Future.microtask(_loadAbilityMethods));
    return WizardState(owner: args.ownerUserId == null ? null : (userId: args.ownerUserId));
  }

  Future<void> _loadRules() async {
    try {
      final rules = await ref.read(dnd5eCharactersRepositoryProvider).campaignRules(campaignId);
      if (!ref.mounted) return;
      final modes = rules.allowedHitPointModes;
      if (modes.isNotEmpty) {
        final fixed = modes.any((m) => m.mode == HpMode.fixed);
        state = state.copyWith(
          hitPointModes: modes,
          hpMode: fixed ? HpMode.fixed : modes.first.mode,
        );
      }
      if (!rules.offersStarterFeat) return;
      state = state.copyWith(offersStarterFeat: true);
    } catch (_) {}
  }

  Future<void> _loadAbilityMethods() async {
    try {
      final methods = await catalog.abilityScoreMethods(campaignId: campaignId);
      if (ref.mounted) setAbilityMethods(methods);
    } catch (_) {}
  }

  void setHpMode(HpMode mode) => state = state.copyWith(hpMode: mode);

  Future<String> submit() async {
    final error = state.validate(state.steps.length - 1);
    if (error != null) throw StateError(error);
    final characters = ref.read(charactersRepositoryProvider);
    final inventory = ref.read(inventoryRepositoryProvider);

    final s = state;
    var id = createdId;
    if (id == null) {
      final created = await characters.create(
        campaignId,
        name: s.name.trim(),
        owner: await ownerToSend(s),
        system: s.creationSystem,
      );
      id = created.id;
      createdId = id;
    }
    if (!sheetSaved) {
      final saved = await dnd5e.patchSheet(id, s.toPatch());
      if (s.hpMode == HpMode.roll && saved is Saved) {
        await dnd5e.patchSheet(id, hpModePatch(saved.detail, HpMode.roll));
      }
      sheetSaved = true;
    }
    if (!originSaved && s.toOriginAnswers().isNotEmpty) {
      await dnd5e.saveOriginChoices(id, s.toOriginAnswers());
      originSaved = true;
    }
    final lines = s.allEquipment;
    while (itemsAdded < lines.length) {
      final line = lines[itemsAdded];
      await inventory.add(id, templateId: line.templateId, quantity: line.qty);
      itemsAdded++;
    }
    if (!trinketAdded) {
      final trinket = s.trinket;
      final description = s.trinketDescription;
      if (trinket != null) {
        await inventory.add(id, templateId: trinket.templateId);
      } else if (description != null) {
        await inventory.add(
          id,
          overrides: ItemOverrides(
            name: trinketItemName(deviceDnd5eL10n()),
            description: [description],
          ),
        );
      }
      trinketAdded = true;
    }
    ref.invalidate(campaignCharactersControllerProvider(campaignId));
    return id;
  }
}

final characterWizardControllerProvider = NotifierProvider.autoDispose
    .family<CharacterWizardController, WizardState, WizardArgs>(CharacterWizardController.new);
