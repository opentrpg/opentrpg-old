import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/campaigns_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  group('detalle: miembros', () {
    testWidgets('lists the members with their role', (tester) async {
      await pumpCampaignDetail(
        tester,
        FakeCampaignsRepository(campaigns: [makeCampaign()]),
        section: 'members',
      );

      expect(find.text('Usuario Demo (you)'), findsOneWidget);
      expect(find.text('Beto'), findsOneWidget);
      expect(find.text('Owner'), findsOneWidget);
      expect(find.text('Player'), findsOneWidget);
    });

    testWidgets('a Player does not see the Add button or menus', (tester) async {
      await pumpCampaignDetail(
        tester,
        FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        section: 'members',
      );

      expect(find.text('Add'), findsNothing);
      expect(find.byType(PopupMenuButton<Object>), findsNothing);
      expect(find.byIcon(Icons.more_vert), findsNothing);
    });

    testWidgets('the search shows results and adds a member', (tester) async {
      final repository = FakeCampaignsRepository(
        campaigns: [makeCampaign()],
        directory: campaignsDirectory,
      );
      await pumpCampaignDetail(tester, repository, section: 'members');

      await tester.tap(find.byKey(const Key('members-add')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('member-search')), 'c');
      await tester.pump(const Duration(milliseconds: 500));
      expect(repository.searches, isEmpty); // below the 2-character minimum

      await tester.enterText(find.byKey(const Key('member-search')), 'carl');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(repository.searches, ['carl']);
      expect(find.text('Carla'), findsOneWidget);
      expect(find.text('carla@example.com'), findsOneWidget);

      await tester.tap(find.byKey(const Key('search-result-u7')));
      await tester.pumpAndSettle();
      expect(repository.campaigns.single.members.map((m) => m.userId), isNot(contains('u7')));
      expect(repository.invitationsByCampaign['c1']!.single.userId, 'u7');
      expect(find.text('Invitation sent to Carla as Player.'), findsOneWidget);
      expect(find.byKey(const Key('invitations-title')), findsOneWidget);
      expect(find.byKey(const Key('invitation-inv-u7')), findsOneWidget);

      await tester.tap(find.byKey(const Key('invitation-cancel-inv-u7')));
      await tester.pumpAndSettle();
      expect(repository.invitationsByCampaign['c1'], isEmpty);
      expect(find.byKey(const Key('invitation-inv-u7')), findsNothing);
    });

    testWidgets('received invitations are accepted or declined from Campaigns', (tester) async {
      final repository = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      repository.pendingInvitations.addAll([
        MyInvitation(
          id: 'inv-a',
          campaignId: 'c9',
          campaignName: 'La tumba',
          role: CampaignRole.player,
          invitedByDisplayName: 'Diego',
          createdAt: DateTime(2026, 1, 1),
        ),
        MyInvitation(
          id: 'inv-b',
          campaignId: 'c8',
          campaignName: 'Dragones',
          role: CampaignRole.dm,
          invitedByDisplayName: 'Ana',
          createdAt: DateTime(2026, 1, 2),
        ),
      ]);
      await pumpCampaignList(tester, repository);

      expect(find.text('Invitation to La tumba'), findsOneWidget);
      expect(find.text('Diego invites you as Player.'), findsOneWidget);
      expect(find.text('Ana invites you as GM.'), findsOneWidget);

      await tester.tap(find.byKey(const Key('invitation-decline-inv-b')));
      await tester.pumpAndSettle();
      expect(repository.pendingInvitations.map((i) => i.id), ['inv-a']);
      expect(find.text('Invitation to Dragones'), findsNothing);

      await tester.tap(find.byKey(const Key('invitation-accept-inv-a')));
      await tester.pumpAndSettle();
      expect(repository.pendingInvitations, isEmpty);
      expect(find.text('Invitation to La tumba'), findsNothing);
    });

    testWidgets('the search does not offer someone who is already a member', (tester) async {
      final repository = FakeCampaignsRepository(
        campaigns: [makeCampaign()],
        directory: campaignsDirectory,
      );
      await pumpCampaignDetail(tester, repository, section: 'members');

      await tester.tap(find.byKey(const Key('members-add')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('member-search')), 'example');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      expect(find.byKey(const Key('search-result-u7')), findsOneWidget);
      expect(find.byKey(const Key('search-result-p2')), findsNothing);
    });
  });
}
