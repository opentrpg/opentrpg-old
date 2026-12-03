import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/campaigns_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  group('detalle: miembros', () {
    testWidgets('the Owner can add a DM; a DM only Player', (tester) async {
      final owner = FakeCampaignsRepository(
        campaigns: [makeCampaign()],
        directory: campaignsDirectory,
      );
      await pumpCampaignDetail(tester, owner, section: 'members');
      await tester.tap(find.byKey(const Key('members-add')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('member-role')), findsOneWidget);
      expect(find.text('DM'), findsOneWidget);

      await tester.tap(find.text('DM'));
      await tester.enterText(find.byKey(const Key('member-search')), 'diego');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('search-result-u8')));
      await tester.pumpAndSettle();
      expect(owner.invitationsByCampaign['c1']!.single.role, CampaignRole.dm);
    });

    testWidgets('a DM cannot choose the DM role when adding', (tester) async {
      final repository = FakeCampaignsRepository(
        campaigns: [makeCampaign(myRole: CampaignRole.dm)],
        directory: campaignsDirectory,
      );
      await pumpCampaignDetail(tester, repository, section: 'members');

      await tester.tap(find.byKey(const Key('members-add')));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('member-role')), findsNothing);
      expect(find.text('They will be added as Player.'), findsOneWidget);
    });

    testWidgets('the Owner changes the role of a player to DM', (tester) async {
      final repository = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      await pumpCampaignDetail(tester, repository, section: 'members');

      await tester.tap(find.byKey(const Key('member-menu-p2')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Change role'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('DM'));
      await tester.pumpAndSettle();

      expect(
        repository.campaigns.single.members.firstWhere((m) => m.userId == 'p2').role,
        CampaignRole.dm,
      );
    });

    testWidgets('the Owner removes a member and has no menu of their own', (tester) async {
      final repository = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      await pumpCampaignDetail(tester, repository, section: 'members');

      expect(find.byKey(const Key('member-menu-u1')), findsNothing);

      await tester.tap(find.byKey(const Key('member-menu-p2')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(repository.campaigns.single.members.map((m) => m.userId), ['u1']);
    });

    testWidgets('a DM can only remove Players and does not change roles', (tester) async {
      final repository = FakeCampaignsRepository(
        campaigns: [
          makeCampaign(
            myRole: CampaignRole.dm,
            members: [
              makeMember(userId: 'owner', displayName: 'Dueña Demo', role: CampaignRole.owner),
              makeMember(userId: 'u1', role: CampaignRole.dm),
              makeMember(userId: 'd2', displayName: 'Otro DM', role: CampaignRole.dm),
              makeMember(userId: 'p2', displayName: 'Beto'),
            ],
          ),
        ],
      );
      await pumpCampaignDetail(tester, repository, section: 'members');

      expect(find.byKey(const Key('member-menu-owner')), findsNothing);
      expect(find.byKey(const Key('member-menu-d2')), findsNothing);
      await tester.tap(find.byKey(const Key('member-menu-p2')));
      await tester.pumpAndSettle();
      expect(find.text('Change role'), findsNothing);
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      expect(repository.campaigns.single.members.map((m) => m.userId), isNot(contains('p2')));
    });
  });
}
