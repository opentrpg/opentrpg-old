import '../models.dart';
import 'controller_base.dart';

mixin SheetActions on CharacterControllerBase {
  Future<SheetSaveResult> saveSheet(SheetPatch patch) async {
    final result = await repository.patchSheet(id, patch);
    switch (result) {
      case Saved(:final detail):
        core.apply(detail);
      case PendingApproval():
        await core.reload();
    }
    return result;
  }

  Future<void> prepareSpells(Map<String, List<String>> classes) async =>
      core.apply(await repository.prepareSpells(id, classes));

  Future<void> keepSpellPreparation() async =>
      core.apply(await repository.keepSpellPreparation(id));

  Future<void> patchCombat(CombatPatch patch) async =>
      core.apply(await repository.patchCombat(id, patch));

  Future<void> revive() async => core.apply(await repository.revive(id));

  Future<DamageOutcome> applyDamage(int amount) async {
    final result = await repository.applyDamage(id, amount);
    core.apply(result.character);
    return result.outcome;
  }

  Future<SheetSaveResult> setCompanion({
    required String beastIndex,
    required String name,
    String? companionId,
    String? ability,
    String? archetype,
    int? hitDiceRolled,
  }) async {
    final result = await repository.setCompanion(
      id,
      beastIndex: beastIndex,
      name: name,
      companionId: companionId,
      ability: ability,
      archetype: archetype,
      hitDiceRolled: hitDiceRolled,
    );
    switch (result) {
      case Saved(:final detail):
        core.apply(detail);
      case PendingApproval():
        await core.reload();
    }
    return result;
  }

  Future<SheetSaveResult> setItemEnhancements(String itemId, List<String> options) async {
    final result = await repository.setItemEnhancements(id, itemId, options);
    switch (result) {
      case Saved(:final detail):
        core.apply(detail);
      case PendingApproval():
        await core.reload();
    }
    return result;
  }

  Future<void> addCompanion({
    required String beastIndex,
    required String name,
    String? ability,
    String? archetype,
  }) async => core.apply(
    await repository.addCompanion(
      id,
      beastIndex: beastIndex,
      name: name,
      ability: ability,
      archetype: archetype,
    ),
  );

  Future<void> setCompanionImprovements(String companionId, Map<String, int> bonuses) async =>
      core.apply(await repository.setCompanionImprovements(id, companionId, bonuses));

  Future<void> trackCompanionHp({int? delta, int? current, String? companionId}) async =>
      core.apply(
        await repository.trackCompanionHp(
          id,
          delta: delta,
          current: current,
          companionId: companionId,
        ),
      );

  Future<void> deleteCompanion({String? companionId}) async {
    await repository.deleteCompanion(id, companionId: companionId);
    await core.reload();
  }

  Future<SheetSaveResult> retrain({
    required String choiceId,
    Map<String, int>? asi,
    String? feat,
    String? ability,
  }) async {
    final result = await repository.retrain(
      id,
      choiceId: choiceId,
      asi: asi,
      feat: feat,
      ability: ability,
    );
    switch (result) {
      case Saved(:final detail):
        core.apply(detail);
      case PendingApproval():
        await core.reload();
    }
    return result;
  }

  Future<void> replaceInvalidChoices(List<LevelUpChoiceAnswer> answers) async =>
      core.apply(await repository.replaceInvalidChoices(id, answers));

  Future<void> acknowledgeContentNotice(String type, String index) async =>
      core.apply(await repository.acknowledgeContentNotice(id, type, index));
}
