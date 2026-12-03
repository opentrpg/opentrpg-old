import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/alert_cue.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/network/local_writes.dart';
import 'package:opentrpg_dnd5e/sounds/change_cue.dart';

import '../helpers/character_fakes.dart';

CharacterDetail _sheet({int hp = 20, int temp = 3, int used = 0}) => CharacterDetail.fromJson(
  makeCharacterJson(
    hitPointsCurrent: hp,
    temporaryHitPoints: temp,
    resources: [
      {'id': 'r1', 'name': 'Second Wind', 'max': 1, 'used': used, 'recharge': 'ShortRest'},
    ],
  ),
);

void main() {
  test('a change to the own sheet picks the game cue', () {
    expect(dnd5eChangeCue(_sheet(), _sheet(hp: 15)), AlertCue.damage);
    expect(dnd5eChangeCue(_sheet(), _sheet(temp: 0)), AlertCue.damage);
    expect(dnd5eChangeCue(_sheet(), _sheet(hp: 0)), AlertCue.down);
    expect(dnd5eChangeCue(_sheet(hp: 5), _sheet(hp: 12, temp: 0)), AlertCue.heal);
    expect(dnd5eChangeCue(_sheet(used: 1), _sheet()), AlertCue.recover);
    expect(dnd5eChangeCue(_sheet(), _sheet(used: 1)), isNull);
  });

  test('writes of this device mark the character for a few seconds', () {
    var now = DateTime(2026, 12, 4, 20);
    final writes = LocalWrites(() => now)
      ..markPath('/api/v1/systems/dnd5e/characters/0f8fad5b-d9cb-469f-a165-70867728950e/hp');

    expect(writes.recent('0F8FAD5B-D9CB-469F-A165-70867728950E'), isTrue);
    expect(writes.recent('ch1'), isFalse);
    now = now.add(LocalWrites.window);
    expect(writes.recent('0f8fad5b-d9cb-469f-a165-70867728950e'), isFalse);
  });
}
