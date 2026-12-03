import '../../models/json_support.dart';

class EntityLabel {
  const EntityLabel({required this.key, required this.label});
  factory EntityLabel.fromJson(Map<String, dynamic> json) =>
      EntityLabel(key: jsonStr(json['key']), label: jsonStr(json['label'], jsonStr(json['key'])));
  final String key;
  final String label;
}

class EntitySharedDamage {
  const EntitySharedDamage({required this.role, required this.fraction});
  factory EntitySharedDamage.fromJson(Map<String, dynamic> json) =>
      EntitySharedDamage(role: jsonStr(json['role']), fraction: jsonStr(json['fraction']));
  final String role;
  final String fraction;
}

class EntityRepairs {
  const EntityRepairs({
    this.quickTime,
    this.quickLabel,
    this.shortRestHitDice = false,
    this.longRestFull = false,
  });
  factory EntityRepairs.fromJson(Map<String, dynamic>? json) => json == null
      ? const EntityRepairs()
      : EntityRepairs(
          quickTime: jsonStrOrNull(json['quickTime']),
          quickLabel: jsonStrOrNull(json['quickLabel']),
          shortRestHitDice: jsonBool(json['shortRestHitDice']),
          longRestFull: jsonBool(json['longRestFull']),
        );
  final String? quickTime;
  final String? quickLabel;
  final bool shortRestHitDice;
  final bool longRestFull;
  bool get hasQuick => quickTime != null;
  bool get isEmpty => !hasQuick && !shortRestHitDice && !longRestFull;
}

class EntityReplacement {
  const EntityReplacement({required this.totalText, this.text});
  factory EntityReplacement.fromJson(Map<String, dynamic> json) =>
      EntityReplacement(totalText: jsonStr(json['totalText']), text: jsonStrOrNull(json['text']));
  final String totalText;
  final String? text;
}

class EntityOrder {
  const EntityOrder({
    this.orders = const [],
    this.followMaxDistance,
    this.current,
    this.distance,
    this.currentText,
    this.active = false,
    this.text,
  });
  factory EntityOrder.fromJson(Map<String, dynamic> json) => EntityOrder(
    orders: jsonObjects(json['orders'], EntityLabel.fromJson),
    followMaxDistance: jsonInt(json['followMaxDistance']),
    current: jsonStrOrNull(json['current']),
    distance: jsonInt(json['distance']),
    currentText: jsonStrOrNull(json['currentText']),
    active: jsonBool(json['active']),
    text: jsonStrOrNull(json['text']),
  );
  final List<EntityLabel> orders;
  final int? followMaxDistance;
  final String? current;
  final int? distance;
  final String? currentText;
  final bool active;
  final String? text;
}

class EntityControlInfo {
  const EntityControlInfo({this.convertedActions = const [], this.text});
  factory EntityControlInfo.fromJson(Map<String, dynamic> json) => EntityControlInfo(
    convertedActions: jsonObjects(json['convertedActions'], EntityLabel.fromJson),
    text: jsonStrOrNull(json['text']),
  );
  final List<EntityLabel> convertedActions;
  final String? text;
}

class EntityPermissions {
  const EntityPermissions({
    this.canRepair = false,
    this.canSeat = false,
    this.canInstall = false,
    this.canToggle = false,
  });
  factory EntityPermissions.fromJson(Map<String, dynamic>? json) => json == null
      ? const EntityPermissions()
      : EntityPermissions(
          canRepair: jsonBool(json['canRepair']),
          canSeat: jsonBool(json['canSeat']),
          canInstall: jsonBool(json['canInstall']),
          canToggle: jsonBool(json['canToggle']),
        );
  final bool canRepair;
  final bool canSeat;
  final bool canInstall;
  final bool canToggle;
}

class EntityFormChoice {
  const EntityFormChoice({required this.index, required this.name});
  factory EntityFormChoice.fromJson(Map<String, dynamic> json) => EntityFormChoice(
    index: jsonStr(json['index']),
    name: jsonStr(json['name'], jsonStr(json['index'])),
  );
  final String index;
  final String name;
}
