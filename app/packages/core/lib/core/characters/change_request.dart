import 'character_detail.dart';
import 'character_enums.dart';
import 'json_parsing.dart';

class ChangeRequest {
  const ChangeRequest({
    required this.id,
    required this.campaignId,
    required this.characterId,
    this.characterName = '',
    required this.requestedByUserId,
    this.requestedByDisplayName = '',
    required this.type,
    required this.typeLabel,
    this.payload = const {},
    this.before,
    required this.status,
    this.resolvedByDisplayName,
    this.resolvedAt,
    this.comment,
    this.createdAt,
  });

  factory ChangeRequest.fromJson(Map<String, dynamic> json) => ChangeRequest(
    id: jsonStr(json['id']),
    campaignId: jsonStr(json['campaignId']),
    characterId: jsonStr(json['characterId']),
    characterName: jsonStr(json['characterName']),
    requestedByUserId: jsonStr(json['requestedByUserId']),
    requestedByDisplayName: jsonStr(json['requestedByDisplayName']),
    type: ChangeRequestType.fromApi(json['type']),
    typeLabel: jsonStr(json['typeLabel']),
    payload: jsonMap(json['payload']) ?? const {},
    before: jsonMap(json['before']),
    status: ChangeRequestStatus.fromApi(json['status']),
    resolvedByDisplayName: jsonStrOrNull(json['resolvedByDisplayName']),
    resolvedAt: jsonDate(json['resolvedAt']),
    comment: jsonStrOrNull(json['comment']),
    createdAt: jsonDate(json['createdAt']),
  );

  final String id;
  final String campaignId;
  final String characterId;
  final String characterName;
  final String requestedByUserId;
  final String requestedByDisplayName;
  final ChangeRequestType type;

  final String typeLabel;

  final Map<String, dynamic> payload;

  final Map<String, dynamic>? before;
  final ChangeRequestStatus status;
  final String? resolvedByDisplayName;
  final DateTime? resolvedAt;
  final String? comment;
  final DateTime? createdAt;

  bool get isPending => status == ChangeRequestStatus.pending;
}

sealed class SheetSaveResult {
  const SheetSaveResult();
}

class Saved extends SheetSaveResult {
  const Saved(this.detail);

  final CharacterDetail detail;
}

class PendingApproval extends SheetSaveResult {
  const PendingApproval(this.changeRequest);

  final ChangeRequest changeRequest;
}
