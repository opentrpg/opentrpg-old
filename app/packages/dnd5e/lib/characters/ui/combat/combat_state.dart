import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../models.dart';

const rageRounds = 10;

class RageState {
  const RageState({this.active = false, this.roundsLeft = 0});

  final bool active;
  final int roundsLeft;
}

class RageController extends Notifier<RageState> {
  RageController(this.characterId);

  final String characterId;

  @override
  RageState build() => const RageState();

  void start() => state = const RageState(active: true, roundsLeft: rageRounds);

  void nextRound() {
    final left = state.roundsLeft - 1;
    state = left <= 0 ? const RageState() : RageState(active: true, roundsLeft: left);
  }

  void end() => state = const RageState();
}

final rageControllerProvider = NotifierProvider.family<RageController, RageState, String>(
  RageController.new,
);

int rageDamageBonusOf(CharacterDetail character) {
  final value = character.combat.panelOf('barbarian')?.data['rageDamageBonus'];
  return value is num ? value.toInt() : 0;
}

class WildShapeController extends Notifier<bool> {
  WildShapeController(this.characterId);

  final String characterId;

  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final wildShapeControllerProvider = NotifierProvider.family<WildShapeController, bool, String>(
  WildShapeController.new,
);

class RecklessController extends Notifier<bool> {
  RecklessController(this.characterId);

  final String characterId;

  @override
  bool build() => false;

  void set(bool value) => state = value;
}

final recklessControllerProvider = NotifierProvider.family<RecklessController, bool, String>(
  RecklessController.new,
);
