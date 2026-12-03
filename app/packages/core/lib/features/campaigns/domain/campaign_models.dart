import '../../systems/domain/game_system.dart';

export 'campaign_detail.dart';
export 'campaign_invitations.dart';
export 'campaign_role_labels.dart';

enum CampaignRole {
  owner('Owner'),
  dm('DM'),
  player('Player');

  const CampaignRole(this.apiValue);

  final String apiValue;

  static CampaignRole fromApi(String value) =>
      CampaignRole.values.firstWhere((r) => r.apiValue == value, orElse: () => CampaignRole.player);

  bool atLeast(CampaignRole minimum) => index <= minimum.index;

  bool get isAtLeastDm => atLeast(CampaignRole.dm);

  bool get isOwner => this == CampaignRole.owner;
}

class UserSummary {
  const UserSummary({required this.id, required this.displayName, required this.email});

  factory UserSummary.fromJson(Map<String, dynamic> json) => UserSummary(
    id: json['id'] as String,
    displayName: json['displayName'] as String,
    email: json['email'] as String,
  );

  final String id;
  final String displayName;
  final String email;
}

class Member {
  const Member({
    required this.userId,
    required this.displayName,
    required this.email,
    required this.role,
    required this.joinedAt,
  });

  factory Member.fromJson(Map<String, dynamic> json) => Member(
    userId: json['userId'] as String,
    displayName: json['displayName'] as String,
    email: json['email'] as String,
    role: CampaignRole.fromApi(json['role'] as String),
    joinedAt: DateTime.parse(json['joinedAt'] as String),
  );

  final String userId;
  final String displayName;
  final String email;
  final CampaignRole role;
  final DateTime joinedAt;

  Member copyWith({CampaignRole? role}) => Member(
    userId: userId,
    displayName: displayName,
    email: email,
    role: role ?? this.role,
    joinedAt: joinedAt,
  );
}

class CampaignSummary {
  const CampaignSummary({
    required this.id,
    required this.name,
    required this.description,
    required this.ownerId,
    required this.ownerDisplayName,
    required this.myRole,
    required this.memberCount,
    required this.createdAt,
    this.systemId = defaultGameSystemId,
  });

  factory CampaignSummary.fromJson(Map<String, dynamic> json) => CampaignSummary(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    ownerId: json['ownerId'] as String,
    ownerDisplayName: json['ownerDisplayName'] as String,
    myRole: CampaignRole.fromApi(json['myRole'] as String),
    memberCount: json['memberCount'] as int,
    createdAt: DateTime.parse(json['createdAt'] as String),
    systemId: json['systemId'] as String? ?? defaultGameSystemId,
  );

  final String id;
  final String name;
  final String description;
  final String ownerId;
  final String ownerDisplayName;
  final CampaignRole myRole;
  final int memberCount;
  final DateTime createdAt;

  final String systemId;
}

abstract final class MemberPermissions {
  static bool canChangeRole(CampaignRole myRole, Member member) =>
      myRole.isOwner && !member.role.isOwner;

  static bool canRemove(CampaignRole myRole, String myUserId, Member member) {
    if (member.userId == myUserId || member.role.isOwner) return false;
    return switch (myRole) {
      CampaignRole.owner => true,
      CampaignRole.dm => member.role == CampaignRole.player,
      CampaignRole.player => false,
    };
  }
}
