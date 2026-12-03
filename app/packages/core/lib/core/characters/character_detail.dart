import 'change_request.dart';
import 'character_enums.dart';
import 'json_parsing.dart';
import 'rest_models.dart';

class CharacterDetail {
  const CharacterDetail({
    required this.id,
    required this.campaignId,
    this.ownerUserId,
    this.ownerDisplayName,
    required this.name,
    required this.status,
    this.copperPieces = 0,
    this.notes = '',
    this.backstory = '',
    this.personalityTraits = '',
    this.ideals = '',
    this.bonds = '',
    this.flaws = '',
    this.backgroundDetail = '',
    this.heightInches,
    this.weightPounds,
    this.portraitUrl,
    this.pendingChangeRequests = const [],
    this.pendingRest,
    this.createdAt,
    this.updatedAt,
    this.raw = const {},
  });

  factory CharacterDetail.fromJson(Map<String, dynamic> json) {
    final pendingRest = jsonMap(json['pendingRest']);
    return CharacterDetail(
      id: jsonStr(json['id']),
      campaignId: jsonStr(json['campaignId']),
      ownerUserId: jsonStrOrNull(json['ownerUserId']),
      ownerDisplayName: jsonStrOrNull(json['ownerDisplayName']),
      name: jsonStr(json['name']),
      status: CharacterStatus.fromApi(json['status']),
      copperPieces: jsonInt(json['copperPieces']) ?? 0,
      notes: jsonStr(json['notes']),
      backstory: jsonStr(json['backstory']),
      personalityTraits: jsonStr(json['personalityTraits']),
      ideals: jsonStr(json['ideals']),
      bonds: jsonStr(json['bonds']),
      flaws: jsonStr(json['flaws']),
      backgroundDetail: jsonStr(json['backgroundDetail']),
      heightInches: jsonInt(json['heightInches']),
      weightPounds: jsonInt(json['weightPounds']),
      portraitUrl: jsonStrOrNull(json['portraitUrl']),
      pendingChangeRequests: jsonObjects(json['pendingChangeRequests'], ChangeRequest.fromJson),
      pendingRest: pendingRest == null ? null : PendingRest.fromJson(pendingRest),
      createdAt: jsonDate(json['createdAt']),
      updatedAt: jsonDate(json['updatedAt']),
      raw: json,
    );
  }

  final String id;
  final String campaignId;
  final String? ownerUserId;
  final String? ownerDisplayName;
  final String name;
  final CharacterStatus status;

  final int copperPieces;
  final String notes;
  final String backstory;

  final String personalityTraits;
  final String ideals;
  final String bonds;
  final String flaws;
  final String backgroundDetail;

  bool get hasPersonality =>
      [personalityTraits, ideals, bonds, flaws, backgroundDetail].any((t) => t.trim().isNotEmpty);

  final int? heightInches;
  final int? weightPounds;
  final String? portraitUrl;
  final List<ChangeRequest> pendingChangeRequests;

  final PendingRest? pendingRest;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final Map<String, dynamic> raw;

  bool get hasPendingActivation => pendingChangeRequests.any(
    (r) => r.type == ChangeRequestType.activate && r.status == ChangeRequestStatus.pending,
  );
}
