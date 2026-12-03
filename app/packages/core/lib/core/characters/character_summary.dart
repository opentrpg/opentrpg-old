import 'character_enums.dart';
import 'json_parsing.dart';

class CharacterSummary {
  const CharacterSummary({
    required this.id,
    required this.campaignId,
    this.ownerUserId,
    this.ownerDisplayName,
    this.previousOwnerName,
    required this.name,
    required this.status,
    this.portraitUrl,
    this.raw = const {},
  });

  factory CharacterSummary.fromJson(Map<String, dynamic> json) => CharacterSummary(
    id: jsonStr(json['id']),
    campaignId: jsonStr(json['campaignId']),
    ownerUserId: jsonStrOrNull(json['ownerUserId']),
    ownerDisplayName: jsonStrOrNull(json['ownerDisplayName']),
    previousOwnerName: jsonStrOrNull(json['previousOwnerName']),
    name: jsonStr(json['name']),
    status: CharacterStatus.fromApi(json['status']),
    portraitUrl: jsonStrOrNull(json['portraitUrl']),
    raw: json,
  );

  final String id;
  final String campaignId;

  final String? ownerUserId;
  final String? ownerDisplayName;

  final String? previousOwnerName;
  final String name;
  final CharacterStatus status;
  final String? portraitUrl;

  final Map<String, dynamic> raw;

  bool get isAwaitingAssignment => previousOwnerName != null && ownerUserId == null;
}
