import 'companion_json.dart';

class CompanionHitDice {
  const CompanionHitDice({
    required this.text,
    required this.count,
    required this.max,
    this.rolled,
    this.rolledCount,
    this.pending = false,
  });
  factory CompanionHitDice.fromJson(Map<String, dynamic> json) => CompanionHitDice(
    text: companionStr(json['text']),
    count: companionInt(json['count']) ?? 0,
    max: companionInt(json['max']) ?? 0,
    rolled: companionInt(json['rolled']),
    rolledCount: companionInt(json['rolledCount']),
    pending: json['pending'] == true,
  );
  final String text;
  final int count;
  final int max;
  final int? rolled;
  final int? rolledCount;
  final bool pending;
}

class CompanionImprovements {
  const CompanionImprovements({this.earned = 0, this.used = 0});
  factory CompanionImprovements.fromJson(Map<String, dynamic> json) => CompanionImprovements(
    earned: companionInt(json['earned']) ?? 0,
    used: companionInt(json['used']) ?? 0,
  );
  final int earned;
  final int used;
  bool get open => used < earned;
}

class CompanionSave {
  const CompanionSave({required this.dc, required this.ability});
  factory CompanionSave.fromJson(Map<String, dynamic> json) =>
      CompanionSave(dc: companionInt(json['dc']) ?? 0, ability: companionStr(json['ability']));
  final int dc;
  final String ability;
}

T? companionObject<T>(Object? value, T Function(Map<String, dynamic>) parse) =>
    value is Map ? parse(Map<String, dynamic>.from(value)) : null;
