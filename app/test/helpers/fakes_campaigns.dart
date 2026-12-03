import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'fakes_auth.dart';
import 'fakes_campaigns_base.dart';

class FakeCampaignsRepository extends FakeCampaignsBase {
  FakeCampaignsRepository({super.campaigns, super.directory, super.currentUserId});

  final Map<String, List<CampaignInvitation>> invitationsByCampaign = {};
  final List<MyInvitation> pendingInvitations = [];

  @override
  Future<CampaignInvitation> invite(
    String id, {
    required String userId,
    required CampaignRole role,
  }) async {
    fail();
    final campaign = byId(id);
    if (campaign.members.any((m) => m.userId == userId)) throw dioError(409);
    final list = invitationsByCampaign.putIfAbsent(id, () => []);
    if (list.any((i) => i.userId == userId)) throw dioError(409);
    final user = directory.firstWhere((u) => u.id == userId);
    final invitation = CampaignInvitation(
      id: 'inv-${user.id}',
      userId: user.id,
      displayName: user.displayName,
      email: user.email,
      role: role,
      invitedByDisplayName: 'Yo',
      createdAt: DateTime(2026, 1, 1),
    );
    list.add(invitation);
    return invitation;
  }

  @override
  Future<List<CampaignInvitation>> invitations(String id) async {
    fail();
    return [...?invitationsByCampaign[id]];
  }

  @override
  Future<void> cancelInvitation(String id, String invitationId) async {
    fail();
    invitationsByCampaign[id]?.removeWhere((i) => i.id == invitationId);
  }

  @override
  Future<List<MyInvitation>> myInvitations() async {
    fail();
    return [...pendingInvitations];
  }

  @override
  Future<Member> acceptInvitation(String invitationId) async {
    fail();
    final index = pendingInvitations.indexWhere((i) => i.id == invitationId);
    if (index < 0) throw dioError(404);
    final invitation = pendingInvitations.removeAt(index);
    final member = makeMember(userId: currentUserId, role: invitation.role);
    final campaignIndex = indexOf(invitation.campaignId);
    if (campaignIndex >= 0) {
      final campaign = campaigns[campaignIndex];
      campaigns[campaignIndex] = campaign.copyWith(members: [...campaign.members, member]);
    }
    return member;
  }

  @override
  Future<void> declineInvitation(String invitationId) async {
    fail();
    if (!pendingInvitations.any((i) => i.id == invitationId)) throw dioError(404);
    pendingInvitations.removeWhere((i) => i.id == invitationId);
  }

  @override
  Future<Member> changeMemberRole(String id, String userId, {required CampaignRole role}) async {
    fail();
    final campaign = byId(id);
    final members = [
      for (final m in campaign.members) m.userId == userId ? m.copyWith(role: role) : m,
    ];
    campaigns[indexOf(id)] = campaign.copyWith(members: members);
    return members.firstWhere((m) => m.userId == userId);
  }

  @override
  Future<void> removeMember(String id, String userId) async {
    fail();
    final campaign = byId(id);
    campaigns[indexOf(id)] = campaign.copyWith(
      members: campaign.members.where((m) => m.userId != userId).toList(),
    );
  }

  @override
  Future<void> leave(String id) async {
    fail();
    campaigns.removeAt(indexOf(id));
  }

  @override
  Future<CampaignDetail> transferOwnership(
    String id, {
    required String toUserId,
    required CampaignRole previousOwnerRole,
  }) async {
    fail();
    final campaign = byId(id);
    final target = campaign.members.firstWhere((m) => m.userId == toUserId);
    final members = [
      for (final m in campaign.members)
        if (m.userId == toUserId)
          m.copyWith(role: CampaignRole.owner)
        else if (m.userId == currentUserId)
          m.copyWith(role: previousOwnerRole)
        else
          m,
    ];
    final updated = campaign.copyWith(
      ownerId: target.userId,
      ownerDisplayName: target.displayName,
      myRole: previousOwnerRole,
      members: members,
    );
    campaigns[indexOf(id)] = updated;
    return updated;
  }

  @override
  Future<List<UserSummary>> searchUsers(String query, {int limit = 10}) async {
    fail();
    searches.add(query);
    final q = query.toLowerCase();
    return directory
        .where((u) => u.displayName.toLowerCase().contains(q) || u.email.toLowerCase().contains(q))
        .take(limit)
        .toList();
  }
}

final fakeCampaignsOverride = campaignsRepositoryProvider.overrideWithValue(
  FakeCampaignsRepository(),
);
