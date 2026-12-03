import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../models.dart';
import 'activity_log.dart';
import 'controller_base.dart';
import 'sheet_actions.dart';

mixin SpellActions on CharacterControllerBase, CharacterActivityLog, SheetActions {
  Future<void> setConcentration(String? spellIndex) async {
    await repository.setConcentration(id, spellIndex);
    final conditions = ref.read(characterControllerProvider(id)).value?.conditions;
    final marked = conditions?.any((c) => c.index == concentrationConditionIndex) ?? false;
    if (conditions != null && spellIndex != null && !marked) {
      await patchCombat(
        CombatPatch(
          conditions: [
            ...conditions,
            const CharacterCondition(index: concentrationConditionIndex),
          ],
        ),
      );
      return;
    }
    if (conditions != null && spellIndex == null && marked) {
      await patchCombat(
        CombatPatch(
          conditions: [
            for (final c in conditions)
              if (c.index != concentrationConditionIndex) c,
          ],
        ),
      );
      return;
    }
    await core.reload();
  }

  Future<void> markRitual(String spellIndex, String name) async {
    final conditions = ref.read(characterControllerProvider(id)).value?.conditions;
    if (conditions == null) return core.reload();
    final index = '$ritualConditionPrefix$spellIndex';
    if (conditions.any((c) => c.index == index)) return;
    await patchCombat(
      CombatPatch(
        conditions: [
          ...conditions,
          CharacterCondition(index: index, note: name),
        ],
      ),
    );
  }

  Future<void> classAction(String action, [Map<String, dynamic> body = const {}]) async {
    core.apply(await repository.classAction(id, action, body));
    final amount = body['amount'];
    report(
      actionTitle(action),
      detail: action == 'lay-on-hands' && amount is int
          ? body['targetSelf'] == false
                ? logStrings.characterActivityLayOnHandsOther(amount)
                : logStrings.characterActivityLayOnHandsSelf(amount)
          : null,
    );
  }

  Future<List<PanelEffectResult>> runClassAction(
    String classIndex,
    String rowId,
    Map<String, Object?> params, {
    required String title,
  }) async {
    final run = await repository.runClassAction(id, classIndex, rowId, params);
    core.apply(run.character);
    report(title);
    return run.results;
  }

  Future<void> rage() => classAction('rage');

  Future<void> layOnHands(int amount, {bool targetSelf = true, String? note}) =>
      classAction('lay-on-hands', {'amount': amount, 'targetSelf': targetSelf, 'note': ?note});

  Future<void> arcaneRecovery(List<int> slotLevels) =>
      classAction('arcane-recovery', {'slotLevels': slotLevels});

  Future<void> naturalRecovery(List<int> slotLevels) =>
      classAction('natural-recovery', {'slotLevels': slotLevels});

  Future<String> divineSmite(int slotLevel) async {
    final result = await repository.divineSmite(id, slotLevel);
    core.apply(result.character);
    report(
      logStrings.characterActivityDivineSmite,
      detail: logStrings.characterActivitySmiteDetail(slotLevel, result.damageDice),
    );
    return result.damageDice;
  }

  Future<SpellCastResult> castSpell(
    String spellIndex, {
    String? classIndex,
    int? level,
    bool ritual = false,
  }) async {
    final result = await repository.castSpell(
      id,
      spellIndex,
      classIndex: classIndex,
      level: level,
      ritual: ritual,
    );
    core.apply(result.character);
    final name = result.character.dnd5e.spells
        .where((s) => s.spellIndex == spellIndex)
        .firstOrNull
        ?.name;
    report(
      name ?? spellIndex,
      detail: switch (result.cost) {
        SpellCastCost.ritual => logStrings.characterActivityCastRitual,
        _ when result.slotLevel != null => logStrings.characterActivityCastSlot(result.slotLevel!),
        _ => logStrings.characterActivityCast,
      },
    );
    return result;
  }
}
