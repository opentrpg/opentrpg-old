import 'package:opentrpg_core/core/alerts/alert_cue.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../models.dart';
import 'activity_log.dart';
import 'controller_base.dart';

mixin ResourceActions on CharacterControllerBase, CharacterActivityLog {
  Future<void> saveResourceRolls(String resourceId, List<int> values) async =>
      core.apply(await repository.saveResourceRolls(id, resourceId, values));

  Future<void> rechargeOnInitiative() async =>
      core.apply(await repository.rechargeOnInitiative(id));

  Future<bool> rechargeRoll(String resourceId, int value) async {
    final result = await repository.rechargeRoll(id, resourceId, value);
    core.apply(result.character);
    return result.recharged;
  }

  Future<void> spendSpellSlot(int level, {int amount = 1}) async {
    await repository.spendSpellSlot(id, level, amount: amount);
    cue(AlertCue.spend);
    await core.reload();
  }

  Future<void> restoreSpellSlot(int level, {int amount = 1}) async {
    await repository.restoreSpellSlot(id, level, amount: amount);
    cue(AlertCue.recover);
    await core.reload();
  }

  Future<void> spendResource(String resourceId, {int amount = 1}) async {
    await repository.spendResource(id, resourceId, amount: amount);
    cue(AlertCue.spend);
    await core.reload();
    final resource = ref
        .read(characterControllerProvider(id))
        .value
        ?.dnd5e
        .resources
        .where((r) => r.id == resourceId)
        .firstOrNull;
    if (resource != null) {
      report(
        resource.name,
        detail: logStrings.characterActivityResourceLeft(
          resource.max - resource.used,
          resource.max,
        ),
      );
    }
  }

  Future<void> restoreResource(String resourceId, {int amount = 1}) async {
    await repository.restoreResource(id, resourceId, amount: amount);
    cue(AlertCue.recover);
    await core.reload();
  }

  Future<void> setCounter(String key, int value) async =>
      core.apply(await repository.setCounter(id, key, value));

  Future<void> addCounterEvent(CounterEvent on, int amount) async =>
      core.apply(await repository.addCounterEvent(id, on, amount));

  Future<CounterActionResult> runCounterAction(String key, {int? value}) async {
    final result = await repository.runCounterAction(id, key, value: value);
    core.apply(result.character);
    return result;
  }

  Future<void> shortRest({
    Map<String, int> hitDice = const {},
    Map<String, Object>? entityHitDice,
  }) async =>
      core.apply(await repository.shortRest(id, hitDice: hitDice, entityHitDice: entityHitDice));

  Future<void> longRest() async => core.apply(await repository.longRest(id));
}
