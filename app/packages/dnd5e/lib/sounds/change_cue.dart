import 'package:opentrpg_core/core/alerts/alert_cue.dart';

import '../characters/models.dart';

AlertCue? dnd5eChangeCue(CharacterDetail before, CharacterDetail after) {
  final was = before.dnd5e;
  final now = after.dnd5e;
  if (was.hitPointsCurrent > 0 && now.hitPointsCurrent == 0) return AlertCue.down;
  final hp =
      (now.hitPointsCurrent + now.temporaryHitPoints) -
      (was.hitPointsCurrent + was.temporaryHitPoints);
  if (hp < 0) return AlertCue.damage;
  if (now.hitPointsCurrent > was.hitPointsCurrent) return AlertCue.heal;
  final used = {for (final r in was.resources) r.id: r.used};
  final recovered = now.resources.any((r) => r.used < (used[r.id] ?? r.used));
  return recovered ? AlertCue.recover : null;
}
