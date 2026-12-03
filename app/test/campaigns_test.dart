import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/fakes.dart';

void main() {
  group('MemberPermissions', () {
    final owner = makeMember(userId: 'o', role: CampaignRole.owner);
    final dm = makeMember(userId: 'd', role: CampaignRole.dm);
    final player = makeMember(userId: 'p');

    test('solo el Owner cambia roles, y nunca el del Owner', () {
      expect(MemberPermissions.canChangeRole(CampaignRole.owner, player), isTrue);
      expect(MemberPermissions.canChangeRole(CampaignRole.owner, owner), isFalse);
      expect(MemberPermissions.canChangeRole(CampaignRole.dm, player), isFalse);
      expect(MemberPermissions.canChangeRole(CampaignRole.player, player), isFalse);
    });

    test('quitar: Owner a cualquiera salvo sí mismo; DM a Players', () {
      expect(MemberPermissions.canRemove(CampaignRole.owner, 'o', dm), isTrue);
      expect(MemberPermissions.canRemove(CampaignRole.owner, 'o', player), isTrue);
      expect(MemberPermissions.canRemove(CampaignRole.owner, 'o', owner), isFalse);
      expect(MemberPermissions.canRemove(CampaignRole.dm, 'x', player), isTrue);
      expect(MemberPermissions.canRemove(CampaignRole.dm, 'x', dm), isFalse);
      expect(MemberPermissions.canRemove(CampaignRole.dm, 'x', owner), isFalse);
      expect(MemberPermissions.canRemove(CampaignRole.player, 'x', player), isFalse);
    });

    test('los roles se ordenan Owner > DM > Player', () {
      expect(CampaignRole.owner.atLeast(CampaignRole.dm), isTrue);
      expect(CampaignRole.dm.atLeast(CampaignRole.dm), isTrue);
      expect(CampaignRole.player.atLeast(CampaignRole.dm), isFalse);
      expect(CampaignRole.fromApi('DM'), CampaignRole.dm);
    });
  });
}
