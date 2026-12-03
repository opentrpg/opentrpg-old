import '../../models/json_support.dart';
import 'entity_parts.dart';
import 'entity_seat.dart';
import 'entity_slots.dart';

enum EntityStatus {
  active,
  inactive,
  lost;

  static EntityStatus fromApi(Object? value) => switch (value) {
    'inactive' => inactive,
    'lost' => lost,
    _ => active,
  };
}

class CharacterEntity {
  const CharacterEntity({
    required this.id,
    required this.ownerCharacterId,
    required this.key,
    required this.name,
    this.isForm = false,
    this.hitPointsCurrent = 0,
    this.hitPointsMax = 0,
    this.temporaryHitPoints = 0,
    this.armorClass,
    this.size,
    this.speeds = const {},
    this.status = EntityStatus.active,
    this.quickRepair = false,
    this.statusText,
    this.types = const [],
    this.healingExcluded = false,
    this.seats = const [],
    this.sharedDamage = const [],
    this.repairs = const EntityRepairs(),
    this.replacement,
    this.control,
    this.order,
    this.slots = const [],
    this.changeWindow,
    this.slotWindowOpen = false,
    this.toggles = const [],
    this.upgrades = const [],
    this.permissions = const EntityPermissions(),
    this.originalName,
  });
  factory CharacterEntity.fromJson(Map<String, dynamic> json) => CharacterEntity(
    id: jsonStr(json['id']),
    ownerCharacterId: jsonStr(json['ownerCharacterId']),
    key: jsonStr(json['key']),
    name: jsonStr(json['name']),
    isForm: json['kind'] == 'form',
    hitPointsCurrent: jsonInt(json['hitPointsCurrent']) ?? 0,
    hitPointsMax: jsonInt(json['hitPointsMax']) ?? 0,
    temporaryHitPoints: jsonInt(json['temporaryHitPoints']) ?? 0,
    armorClass: jsonInt(json['armorClass']),
    size: jsonStrOrNull(json['size']),
    speeds: jsonIntMap(json['speeds']),
    status: EntityStatus.fromApi(json['status']),
    quickRepair: jsonBool(json['quickRepair']),
    statusText: jsonStrOrNull(json['statusText']),
    types: jsonStrings(json['types']),
    healingExcluded: jsonBool(json['healingExcluded']),
    seats: jsonObjects(json['seats'], EntitySeat.fromJson),
    sharedDamage: jsonObjects(json['sharedDamage'], EntitySharedDamage.fromJson),
    repairs: EntityRepairs.fromJson(jsonMap(json['repairs'])),
    replacement: jsonMap(json['replacement']) == null
        ? null
        : EntityReplacement.fromJson(jsonMap(json['replacement'])!),
    control: jsonMap(json['control']) == null
        ? null
        : EntityControlInfo.fromJson(jsonMap(json['control'])!),
    order: jsonMap(json['order']) == null ? null : EntityOrder.fromJson(jsonMap(json['order'])!),
    slots: jsonObjects(json['slots'], EntitySlot.fromJson),
    changeWindow: jsonStrOrNull(json['changeWindow']),
    slotWindowOpen: jsonBool(json['slotWindowOpen']),
    toggles: jsonObjects(json['toggles'], EntityToggle.fromJson),
    upgrades: jsonObjects(json['upgrades'], EntityUpgrade.fromJson),
    permissions: EntityPermissions.fromJson(jsonMap(json['permissions'])),
    originalName: jsonStrOrNull(json['originalName']),
  );
  final String id;
  final String ownerCharacterId;
  final String key;
  final String name;
  final bool isForm;
  final int hitPointsCurrent;
  final int hitPointsMax;
  final int temporaryHitPoints;
  final int? armorClass;
  final String? size;
  final Map<String, int> speeds;
  final EntityStatus status;
  final bool quickRepair;
  final String? statusText;
  final List<String> types;
  final bool healingExcluded;
  final List<EntitySeat> seats;
  final List<EntitySharedDamage> sharedDamage;
  final EntityRepairs repairs;
  final EntityReplacement? replacement;
  final EntityControlInfo? control;
  final EntityOrder? order;
  final List<EntitySlot> slots;
  final String? changeWindow;
  final bool slotWindowOpen;
  final List<EntityToggle> toggles;
  final List<EntityUpgrade> upgrades;
  final EntityPermissions permissions;
  final String? originalName;
  bool get hasPilot => seats.any((s) => s.role == EntityRole.pilot && s.occupants.isNotEmpty);
  Iterable<EntityOccupant> get occupants => seats.expand((s) => s.occupants);
}
