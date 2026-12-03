import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/server/app_session_epoch.dart';
import '../domain/campaign_models.dart';
import 'campaigns_controller.dart';
import 'campaigns_repository.dart';

class MyInvitationsController extends AsyncNotifier<List<MyInvitation>> {
  CampaignsRepository get _repository => ref.read(campaignsRepositoryProvider);

  @override
  Future<List<MyInvitation>> build() async {
    ref.watch(appSessionEpochProvider);
    return _repository.myInvitations();
  }

  Future<void> reload() async {
    state = await AsyncValue.guard(_repository.myInvitations);
  }

  Future<Member> accept(MyInvitation invitation) async {
    final member = await _repository.acceptInvitation(invitation.id);
    _remove(invitation.id);
    ref.read(campaignRoleCacheProvider.notifier).remember(invitation.campaignId, invitation.role);
    ref.invalidate(campaignsControllerProvider);
    return member;
  }

  Future<void> decline(MyInvitation invitation) async {
    await _repository.declineInvitation(invitation.id);
    _remove(invitation.id);
  }

  void _remove(String id) {
    final current = state.value;
    if (current == null) return;
    state = AsyncData([
      for (final i in current)
        if (i.id != id) i,
    ]);
  }
}

final myInvitationsControllerProvider =
    AsyncNotifierProvider<MyInvitationsController, List<MyInvitation>>(
      MyInvitationsController.new,
      retry: (retryCount, error) => null,
    );
