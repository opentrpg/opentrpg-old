import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_controller.dart';
import 'package:opentrpg_core/features/characters/ui/change_owner_dialog.dart';
import 'package:opentrpg_core/features/session/ui/session_feedback.dart';

import '../../../characters/dnd5e_characters_repository.dart';
import '../../../characters/models.dart' show CharacterCondition, DamageOutcome;
import '../../../characters/ui/combat/combat_support.dart' show promptNumber;
import '../../../characters/ui/combat/concentration_flow.dart' show resolveDamageOutcome;
import '../../../characters/ui/combat/vitals_section.dart' show showConditionPicker;
import '../../../l10n/dnd5e_l10n.dart';
import '../../party_controller.dart';
import '../../party_models.dart';

mixin DmSheetActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String get campaignId;
  TextEditingController get amount;

  int? get amountValue {
    final value = int.tryParse(amount.text.trim());
    return value == null || value < 0 ? null : value;
  }

  Future<void> _adjust(PartyAdjustment adjustment, String success, {String? name}) async {
    var damage = const <DamageOutcome>[];
    final done = await runTableAction(context, () async {
      damage = await ref.read(partyControllerProvider(campaignId).notifier).adjust([adjustment]);
    }, success: success);
    if (!done || !mounted) return;
    setState(amount.clear);
    for (final outcome in damage) {
      if (!mounted) return;
      await resolveDamageOutcome(
        context,
        ref,
        outcome,
        characterId: outcome.characterId,
        characterName: name,
      );
    }
  }

  Future<void> revive(PartyMember m) => runTableAction(context, () async {
    await ref.read(dnd5eCharactersRepositoryProvider).revive(m.id);
    ref.invalidate(partyControllerProvider(campaignId));
  }, success: context.l5e.vitalsRevived(m.name));

  Future<void> damage(PartyMember m) async {
    final value = amountValue;
    if (value == null || value == 0) return;
    await _adjust(
      PartyAdjustment(characterId: m.id, hitPointsDelta: -value),
      context.l5e.dmSheetDamaged(m.name, value),
      name: m.name,
    );
  }

  Future<void> heal(PartyMember m) async {
    final value = amountValue;
    if (value == null || value == 0) return;
    await _adjust(
      PartyAdjustment(characterId: m.id, hitPointsDelta: value),
      context.l5e.dmSheetHealed(m.name, value),
    );
  }

  Future<void> setTemporary(PartyMember m) async {
    final value = amountValue;
    if (value == null) return;
    await _adjust(
      PartyAdjustment(characterId: m.id, temporaryHitPoints: value),
      context.l5e.dmSheetTemporarySet(m.name, value),
    );
  }

  Future<void> setMaximum(PartyMember m) async {
    final l = context.l5e;
    final value = await promptNumber(
      context,
      title: l.dmSheetMaxTitle(m.name),
      label: l.dmSheetMaxLabel,
      initial: m.hitPointsMax,
      max: 9999,
      confirmLabel: l.dmSheetSave,
    );
    if (value == null || !mounted) return;
    await _adjust(
      PartyAdjustment(characterId: m.id, hitPointsMax: value),
      value == 0 ? l.dmSheetMaxReset : l.dmSheetMaxUpdated,
    );
  }

  Future<void> addCondition(PartyMember m) async {
    final picked = await showConditionPicker(
      context,
      taken: {'exhaustion', for (final c in m.conditions) c.index},
      campaignId: campaignId,
    );
    if (picked == null || !mounted) return;
    await _adjust(
      PartyAdjustment(
        characterId: m.id,
        addConditions: [CharacterCondition(index: picked.index)],
      ),
      context.l5e.dmSheetConditionAdded(picked.name),
    );
  }

  Future<void> removeCondition(PartyMember m, String index, String name) => _adjust(
    PartyAdjustment(characterId: m.id, removeConditions: [index]),
    context.l5e.dmSheetConditionRemoved(name),
  );

  Future<void> changeOwner(PartyMember m) async {
    final members =
        ref.read(campaignDetailControllerProvider(campaignId)).value?.members ?? const [];
    final picked = await pickCharacterOwner(
      context,
      characterName: m.name,
      members: members,
      currentOwnerUserId: m.ownerUserId,
    );
    if (picked == null || !mounted) return;
    final name = members.where((p) => p.userId == picked.userId).firstOrNull?.displayName;
    final l = context.l5e;
    await runTableAction(
      context,
      () => ref.read(partyControllerProvider(campaignId).notifier).setOwner(m.id, picked.userId),
      success: name == null ? l.dmSheetNowNpc(m.name) : l.dmSheetNowOwnedBy(m.name, name),
    );
  }
}
