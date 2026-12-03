import 'companion_json.dart';

class CompanionCommand {
  const CompanionCommand({required this.cost, this.oncePerTurn = false});
  factory CompanionCommand.fromJson(Map<String, dynamic> json) =>
      CompanionCommand(cost: companionStr(json['cost']), oncePerTurn: json['oncePerTurn'] == true);
  final String cost;
  final bool oncePerTurn;
}

class CompanionShared {
  const CompanionShared({
    required this.key,
    required this.label,
    this.count = 1,
    this.used = 0,
    this.resourceId,
  });
  factory CompanionShared.fromJson(Map<String, dynamic> json) => CompanionShared(
    key: companionStr(json['key']),
    label: companionStr(json['label'], companionStr(json['key'])),
    count: companionInt(json['count']) ?? 1,
    used: companionInt(json['used']) ?? 0,
    resourceId: companionStrOrNull(json['resourceId']),
  );
  final String key;
  final String label;
  final int count;
  final int used;
  final String? resourceId;
}

class CompanionWithoutOrders {
  const CompanionWithoutOrders({this.when = const [], this.text = '', this.active = false});
  factory CompanionWithoutOrders.fromJson(Map<String, dynamic> json) => CompanionWithoutOrders(
    when: companionStrings(json['when']),
    text: companionStr(json['text']),
    active: json['active'] == true,
  );
  final List<String> when;
  final String text;
  final bool active;
}

class CompanionSpellChannel {
  const CompanionSpellChannel({this.excludeTouch = false, this.text});
  factory CompanionSpellChannel.fromJson(Map<String, dynamic> json) => CompanionSpellChannel(
    excludeTouch: json['excludeTouch'] == true,
    text: companionStrOrNull(json['text']),
  );
  final bool excludeTouch;
  final String? text;

  bool allows(String? range) =>
      !excludeTouch || !(range ?? '').trim().toLowerCase().startsWith('touch');
}
