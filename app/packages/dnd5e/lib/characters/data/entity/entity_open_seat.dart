import '../../models/json_support.dart';
import 'entity_seat.dart';

class OpenSeat {
  const OpenSeat({
    required this.key,
    this.role = EntityRole.pilot,
    this.sizes = const [],
    this.fromLevel,
  });
  factory OpenSeat.fromJson(Map<String, dynamic> json) => OpenSeat(
    key: jsonStr(json['key']),
    role: EntityRole.fromApi(json['role']),
    sizes: jsonStrings(json['sizes']),
    fromLevel: jsonInt(json['fromLevel']),
  );
  final String key;
  final EntityRole role;
  final List<String> sizes;
  final int? fromLevel;
}

class OpenSeatVehicle {
  const OpenSeatVehicle({
    required this.entityId,
    required this.name,
    required this.ownerCharacterId,
    required this.ownerCharacterName,
    this.seats = const [],
  });
  factory OpenSeatVehicle.fromJson(Map<String, dynamic> json) => OpenSeatVehicle(
    entityId: jsonStr(json['entityId']),
    name: jsonStr(json['name']),
    ownerCharacterId: jsonStr(json['ownerCharacterId']),
    ownerCharacterName: jsonStr(json['ownerCharacterName']),
    seats: jsonObjects(json['seats'], OpenSeat.fromJson),
  );
  final String entityId;
  final String name;
  final String ownerCharacterId;
  final String ownerCharacterName;
  final List<OpenSeat> seats;
}
