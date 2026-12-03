import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

String changedSinceMessage(Dnd5eLocalizations l, String name) => l.combatUndoChangedSince(name);

String damageMessage(
  Dnd5eLocalizations l,
  CharacterDetail after,
  int amount, {
  List<String> concentration = const [],
}) => [l.combatUndoDamage(amount, after.name), ...concentration].join(' · ');

String? healMessage(Dnd5eLocalizations l, CharacterDetail before, CharacterDetail after) {
  final healed = after.hitPointsCurrent - before.hitPointsCurrent;
  return healed <= 0 ? null : l.combatUndoHeal(healed, after.name);
}

String? temporaryMessage(Dnd5eLocalizations l, CharacterDetail before, CharacterDetail after) {
  final delta = after.temporaryHitPoints - before.temporaryHitPoints;
  if (delta == 0) return null;
  return l.combatUndoTemporary(delta > 0 ? 'gain' : 'loss', delta.abs(), after.name);
}
