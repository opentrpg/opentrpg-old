import 'json_parsing.dart';

String restKindOf(Object? value) => jsonStr(value).toLowerCase();

class PendingRest {
  const PendingRest({
    required this.id,
    required this.kind,
    this.payload = const {},
    this.requestedAt,
  });

  factory PendingRest.fromJson(Map<String, dynamic> json) => PendingRest(
    id: jsonStr(json['id']),
    kind: restKindOf(json['kind']),
    payload: Map<String, Object?>.of(json),
    requestedAt: jsonDate(json['requestedAt']),
  );

  final String id;
  final String kind;

  final Map<String, Object?> payload;
  final DateTime? requestedAt;
}

class RestRequest {
  const RestRequest({
    required this.id,
    this.campaignId = '',
    required this.characterId,
    this.characterName = '',
    this.requestedByDisplayName = '',
    required this.kind,
    this.payload = const {},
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
    kind: restKindOf(json['kind']),
    payload: Map<String, Object?>.of(json),
    status: jsonStr(json['status'], 'Pending'),
    requestedAt: jsonDate(json['requestedAt']),
    comment: jsonStrOrNull(json['comment']),
  );

  final String id;
  final String campaignId;
  final String characterId;
  final String characterName;
  final String requestedByDisplayName;
  final String kind;

  final Map<String, Object?> payload;

  final String status;
  final DateTime? requestedAt;
  final String? comment;

  bool get isPending => status == 'Pending';

  PendingRest get pending =>
      PendingRest(id: id, kind: kind, payload: payload, requestedAt: requestedAt);
}
