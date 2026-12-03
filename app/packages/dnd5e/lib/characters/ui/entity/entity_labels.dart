import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/format/term_format.dart';
import '../../models.dart';
import '../../../ui/measure_format.dart';

String entityRoleLabel(Dnd5eLocalizations l, EntityRole role) =>
    role == EntityRole.pilot ? l.entityRolePilot : l.entityRolePassenger;

String entityRoleOf(Dnd5eLocalizations l, String role) =>
    entityRoleLabel(l, EntityRole.fromApi(role));

String? entityStatusLabel(Dnd5eLocalizations l, EntityStatus status) => switch (status) {
  EntityStatus.active => null,
  EntityStatus.inactive => l.entityStatusInactive,
  EntityStatus.lost => l.entityStatusLost,
};

String entitySummaryLine(Dnd5eLocalizations l, CharacterEntity e) => [
  e.isForm ? l.entityKindForm : l.entityKindVehicle,
  if (e.size != null) sizeLabel(e.size!),
  if (e.speeds['walk'] case final walk?) l.entitySpeed(formatFeet(walk)),
].join(' · ');

String entitySeatLine(Dnd5eLocalizations l, EntitySeat seat) => [
  entityRoleLabel(l, seat.role),
  if (seat.sizes.isNotEmpty) seat.sizes.map(sizeLabel).join(', '),
  if (seat.enterCostLabel.isNotEmpty) l.entitySeatEnterCost(seat.enterCostLabel),
  if (seat.exitCostLabel.isNotEmpty) l.entitySeatExitCost(seat.exitCostLabel),
  if (seat.fromLevel case final level?) l.entitySeatFromLevel(level),
].join(' · ');

String entityWindowLabel(Dnd5eLocalizations l, CharacterEntity e) => [
  e.slotWindowOpen ? l.entityWindowOpen : l.entityWindowClosed,
  switch (e.changeWindow) {
    'shortOrLongRest' => l.entityWindowShortOrLong,
    'any' => l.entityWindowAny,
    _ => l.entityWindowLongRest,
  },
].join(' · ');

String entitySlotLine(Dnd5eLocalizations l, EntitySlot slot) => [
  slot.name,
  l.entitySlotCount(slot.count),
  switch (slot.categories) {
    ['martial'] => l.entitySlotMartial,
    ['simple'] => l.entitySlotSimple,
    _ => l.entitySlotWeapons,
  },
  if (slot.range == 'melee') l.entitySlotMelee,
  if (slot.range == 'ranged') l.entitySlotRanged,
  if (slot.twoHanded) l.entitySlotTwoHanded,
  ...slot.reloadLabels,
].join(' · ');
