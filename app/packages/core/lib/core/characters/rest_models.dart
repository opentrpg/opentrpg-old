import 'character_strings.dart';
import 'json_parsing.dart';

enum RestKind {
  short('short', 'Short'),
  long('long', 'Long');

  const RestKind(this.requestValue, this.apiValue);

  final String requestValue;

  final String apiValue;

  String get label {
    final s = characterStrings();
    return this == RestKind.short ? s.restKindShort : s.restKindLong;
  }

  static RestKind fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, RestKind.short);
}

class PendingRest {
  const PendingRest({
    required this.id,
    required this.kind,
    this.hitDice = const {},
    this.requestedAt,
  });

  factory PendingRest.fromJson(Map<String, dynamic> json) => PendingRest(
    id: jsonStr(json['id']),
    kind: RestKind.fromApi(json['kind']),
    hitDice: hitDiceMap(json['hitDice']),
    requestedAt: jsonDate(json['requestedAt']),
  );

  final String id;
  final RestKind kind;

  final Map<String, int> hitDice;
  final DateTime? requestedAt;

  int get diceCount => hitDice.values.fold(0, (sum, n) => sum + n);

  String get description {
    final s = characterStrings();
    if (kind == RestKind.long) return s.restDescriptionLong;
    if (diceCount == 0) return s.restDescriptionShort;
    return s.restDescriptionShortDice(diceCount);
  }
}

class RestRequest {
  const RestRequest({
    required this.id,
    this.campaignId = '',
    required this.characterId,
    this.characterName = '',
    this.requestedByDisplayName = '',
    required this.kind,
    this.hitDice = const {},
    this.status = 'Pending',
    this.requestedAt,
    this.comment,
  });

  factory RestRequest.fromJson(Map<String, dynamic> json) => RestRequest(
    id: jsonStr(json['id']),
    campaignId: jsonStr(json['campaignId']),
    characterId: jsonStr(json['characterId']),
    characterName: jsonStr(json['characterName']),
    requestedByDisplayName: jsonStr(json['requestedByDisplayName']),
    kind: RestKind.fromApi(json['kind']),
    hitDice: hitDiceMap(json['hitDice']),
    status: jsonStr(json['status'], 'Pending'),
    requestedAt: jsonDate(json['requestedAt']),
    comment: jsonStrOrNull(json['comment']),
  );

  final String id;
  final String campaignId;
  final String characterId;
  final String characterName;
  final String requestedByDisplayName;
  final RestKind kind;

  final Map<String, int> hitDice;

  final String status;
  final DateTime? requestedAt;
  final String? comment;

  bool get isPending => status == 'Pending';

  int get diceCount => hitDice.values.fold(0, (sum, n) => sum + n);

  String get description =>
      PendingRest(id: id, kind: kind, hitDice: hitDice, requestedAt: requestedAt).description;
}
