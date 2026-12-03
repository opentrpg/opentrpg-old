import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/dice/data/dice_controller.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_dnd5e/characters/domain/combat_math.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/dice_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  group('combat_math', () {
    test('el daño consume primero los PG temporales y no baja de 0', () {
      expect(applyDamage(hp: 20, temp: 3, amount: 2), (hp: 20, temp: 1));
      expect(applyDamage(hp: 20, temp: 3, amount: 5), (hp: 18, temp: 0));
      expect(applyDamage(hp: 4, temp: 0, amount: 9), (hp: 0, temp: 0));
    });

    test('la curación no pasa del máximo', () {
      expect(applyHealing(hp: 20, max: 28, amount: 5), 25);
      expect(applyHealing(hp: 20, max: 28, amount: 50), 28);
      expect(applyHealing(hp: 0, max: 0, amount: 3), 3);
    });

    test('una salvación de muerte tirada suma éxito, fallo, dos fallos o 1 PG', () {
      final success = applyDeathSaveRoll(natural: 10, successes: 1, failures: 1);
      expect((success.successes, success.failures, success.revived), (2, 1, false));
      final failure = applyDeathSaveRoll(natural: 9, successes: 1, failures: 1);
      expect((failure.successes, failure.failures), (1, 2));
      final one = applyDeathSaveRoll(natural: 1, successes: 0, failures: 2);
      expect(one.failures, 3);
      final twenty = applyDeathSaveRoll(natural: 20, successes: 2, failures: 2);
      expect((twenty.successes, twenty.failures, twenty.revived), (0, 0, true));
      expect(applyDeathSaveRoll(natural: 15, successes: 3, failures: 0).successes, 3);
    });

    test('las salvaciones de muerte se marcan y se desmarcan', () {
      expect(toggleDeathSave(0, 0), 1);
      expect(toggleDeathSave(1, 2), 3);
      expect(toggleDeathSave(2, 1), 1);
      expect(toggleDeathSave(3, 0), 1);
    });
  });

  group('historial y favoritos', () {
    DiceResult roll(String text) => DiceExpression.parse(text).roll(SequenceRandom.always(3));

    Future<ProviderContainer> open(Map<String, Object> stored, {SharedPreferences? prefs}) async {
      SharedPreferences.setMockInitialValues(stored);
      final container = ProviderContainer(
        overrides: [
          localPreferencesProvider.overrideWithValue(
            prefs ?? await SharedPreferences.getInstance(),
          ),
          dnd5eSystemsOverride(),
        ],
      );
      addTearDown(container.dispose);
      return container;
    }

    test('guarda las últimas 100 tiradas y las recupera al reabrir', () async {
      final container = await open({});
      final controller = container.read(diceControllerProvider.notifier);
      for (var i = 0; i < 105; i++) {
        controller.record(roll('1d20+$i'), label: i == 104 ? 'Última' : null);
      }
      controller.toggleFavorite('2d6+3');

      final state = container.read(diceControllerProvider);
      expect(state.history, hasLength(diceHistoryLimit));
      expect(state.history.first.expression, '1d20+104');
      expect(state.history.first.label, 'Última');
      expect(state.history.first.total, 3 + 104);
      expect(state.history.last.expression, '1d20+5');
      expect(state.favorites, ['2d6+3']);

      final prefs = await SharedPreferences.getInstance();
      final reopened = ProviderContainer(
        overrides: [localPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(reopened.dispose);
      final restored = reopened.read(diceControllerProvider);
      expect(restored.history, hasLength(diceHistoryLimit));
      expect(restored.history.first.label, 'Última');
      expect(restored.favorites, ['2d6+3']);

      reopened.read(diceControllerProvider.notifier).toggleFavorite('2d6+3');
      reopened.read(diceControllerProvider.notifier).clearHistory();
      expect(reopened.read(diceControllerProvider).history, isEmpty);
      expect(reopened.read(diceControllerProvider).favorites, isEmpty);
      expect(prefs.getStringList('dice.history'), isEmpty);
    });

    test('sin almacenamiento el historial vive en memoria', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);
      container.read(diceControllerProvider.notifier).record(roll('1d6'));
      expect(container.read(diceControllerProvider).history, hasLength(1));
    });

    test(
      'el historial guarda el tipo de tirada y solo resalta ataques y salvaciones de muerte',
      () async {
        final container = await open({});
        final controller = container.read(diceControllerProvider.notifier);
        final one = DiceExpression.parse('1d20+5').roll(SequenceRandom.always(1));
        controller.record(one, label: 'Iniciativa');
        controller.record(one, label: 'Ataque: Espada', kind: RollKind.attack);
        final history = container.read(diceControllerProvider).history;
        expect(history[1].kind, RollKind.check);
        expect(history[1].fumble, isTrue);
        expect(history[1].showsFumble, isFalse);
        expect(history[1].natural, 1);
        expect(history[0].kind, RollKind.attack);
        expect(history[0].showsFumble, isTrue);

        final restored = DiceHistoryEntry.tryFromJson(history[0].toJson())!;
        expect(restored.kind, RollKind.attack);
        expect(restored.natural, 1);
      },
    );

    test('las tiradas guardadas sin tipo se deducen de la etiqueta', () async {
      final container = await open({
        'dice.history': [
          '{"expression":"1d20+5","total":6,"label":"Iniciativa","fumble":true}',
          '{"expression":"1d20+5","total":6,"label":"Ataque: Espada","fumble":true}',
          '{"expression":"1d20","total":20,"label":"Salvación de muerte","critical":true}',
        ],
      });
      final history = container.read(diceControllerProvider).history;
      expect(history.map((e) => e.kind), [RollKind.check, RollKind.attack, RollKind.deathSave]);
      expect(history.map((e) => e.showsFumble || e.showsCritical), [false, true, true]);
    });

    test('las líneas corruptas del historial se saltan y el resto se conserva', () async {
      final container = await open({
        'dice.history': ['no es json', '[]', '{"expression":"1d4","total":3,"detail":"[3]"}'],
      });
      expect(container.read(diceControllerProvider).history.map((e) => e.expression), ['1d4']);
    });
  });
}
