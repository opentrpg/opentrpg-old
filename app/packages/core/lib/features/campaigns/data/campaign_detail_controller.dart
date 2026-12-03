import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../sessions/data/sessions_controllers.dart';
import '../domain/campaign_models.dart';
import 'campaigns_controller.dart';
import 'campaigns_repository.dart';

class CampaignDetailController extends AsyncNotifier<CampaignDetail> {
  CampaignDetailController(this.id);

  final String id;

  CampaignsRepository get _repository => ref.read(campaignsRepositoryProvider);

  @override
  Future<CampaignDetail> build() async => _remember(await _repository.get(id));

  CampaignDetail _remember(CampaignDetail detail) {
    ref.read(campaignRoleCacheProvider.notifier).remember(detail.id, detail.myRole);
    return detail;
  }

  void _refreshList() => ref.invalidate(campaignsControllerProvider);

  Future<void> _reloadMembers() async {
    final members = await _repository.members(id);
    final current = state.value;
    if (current != null) state = AsyncData(current.copyWith(members: members));
    _refreshList();
  }

  Future<void> edit({String? name, String? description}) async {
    state = AsyncData(await _repository.update(id, name: name, description: description));
    _refreshList();
  }

  Future<void> updateSettings({
    String? timeZoneId,
    List<int>? reminderOffsetsMinutes,
    bool? playersCanTakeFromStash,
  }) async {
    final updated = await _repository.updateSettings(
      id,
      timeZoneId: timeZoneId,
      reminderOffsetsMinutes: reminderOffsetsMinutes,
      playersCanTakeFromStash: playersCanTakeFromStash,
    );
    state = AsyncData(updated);
  }

  Future<CampaignInvitation> invite(String userId, CampaignRole role) async {
    final invitation = await _repository.invite(id, userId: userId, role: role);
    ref.invalidate(campaignInvitationsProvider(id));
    return invitation;
  }

  Future<void> cancelInvitation(String invitationId) async {
    await _repository.cancelInvitation(id, invitationId);
    ref.invalidate(campaignInvitationsProvider(id));
  }

  Future<void> refreshMembers() => _reloadMembers();

  Future<void> changeRole(String userId, CampaignRole role) async {
    await _repository.changeMemberRole(id, userId, role: role);
    await _reloadMembers();
  }

  Future<void> removeMember(String userId) async {
    await _repository.removeMember(id, userId);
    await _reloadMembers();
  }

  Future<void> transferOwnership(String toUserId, CampaignRole previousOwnerRole) async {
    state = AsyncData(
      _remember(
        await _repository.transferOwnership(
          id,
          toUserId: toUserId,
          previousOwnerRole: previousOwnerRole,
        ),
      ),
    );
    _refreshList();
  }

  Future<void> leave() async {
    await _repository.leave(id);
    _refreshList();
    ref.invalidate(mySessionsControllerProvider);
  }

  Future<void> delete() async {
    await _repository.delete(id);
    _refreshList();
    ref.invalidate(mySessionsControllerProvider);
  }
}

final campaignDetailControllerProvider = AsyncNotifierProvider.autoDispose
    .family<CampaignDetailController, CampaignDetail, String>(
      CampaignDetailController.new,
      retry: (retryCount, error) => null,
    );

final campaignInvitationsProvider = FutureProvider.autoDispose
    .family<List<CampaignInvitation>, String>(
      (ref, campaignId) => ref.watch(campaignsRepositoryProvider).invitations(campaignId),
    );
