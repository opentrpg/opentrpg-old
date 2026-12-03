import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';

const _promoteConflict =
    'Beto tiene personajes en la campaña (Elara). Reasígnalos o conviértelos en PNJ antes de '
    'nombrarlo DM.';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

FakeCharactersRepository _characters() => FakeCharactersRepository(
  isDm: true,
  characters: [
    makeCharacterJson(id: 'ch1', name: 'Thorin', ownerUserId: null, status: 'Active'),
    makeCharacterJson(
      id: 'ch2',
      name: 'Elara',
      ownerUserId: 'p2',
      ownerDisplayName: 'Beto',
      status: 'Active',
    ),
  ],
);

FakePartyRepository _party() => FakePartyRepository(
  members: [
    makePartyMember(id: 'ch1', name: 'Thorin', ownerUserId: null),
    makePartyMember(id: 'ch2', name: 'Elara', ownerUserId: 'p2'),
  ],
);

void main() {
  group('DM table: change player', () {
    testWidgets('the DM hands an NPC to a player from the quick sheet', (tester) async {
      final characters = _characters();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign()]),
          characters: characters,
          party: _party(),
        ),
      );

      await _tap(tester, find.byKey(const Key('party-npcs-toggle')));
      await _tap(tester, find.byKey(const Key('party-member-ch1')));
      expect(tester.widget<Text>(find.byKey(const Key('dm-sheet-owner'))).data, 'NPC');
      await _tap(tester, find.byKey(const Key('character-owner')));

      expect(find.byKey(const Key('character-owner-dialog')), findsOneWidget);
      expect(find.byKey(const Key('character-owner-u1')), findsNothing);
      expect(find.text('Yo'), findsNothing);
      expect(
        tester.widget<ListTile>(find.byKey(const Key('character-owner-npc'))).enabled,
        isFalse,
      );

      await _tap(tester, find.byKey(const Key('character-owner-p2')));

      expect(characters.ownerChanges.single, (id: 'ch1', ownerUserId: 'p2'));
      expect(find.text('Thorin now belongs to Beto.'), findsOneWidget);
    });

    testWidgets('the DM turns the character of a player into an NPC', (tester) async {
      final characters = _characters();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign()]),
          characters: characters,
          party: _party(),
        ),
      );

      await _tap(tester, find.byKey(const Key('party-member-ch2')));
      await _tap(tester, find.byKey(const Key('character-owner')));
      expect(tester.widget<ListTile>(find.byKey(const Key('character-owner-p2'))).enabled, isFalse);
      await _tap(tester, find.byKey(const Key('character-owner-npc')));

      expect(characters.ownerChanges.single, (id: 'ch2', ownerUserId: null));
      expect(find.text('Elara is now an NPC.'), findsOneWidget);
    });

    testWidgets('the full sheet offers "Change player" to the DM', (tester) async {
      final characters = _characters();
      await pumpRealApp(
        tester,
        location: '/characters/ch2',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign()]),
          characters: characters,
          catalog: FakeCatalogRepository(),
        ),
      );

      await _tap(tester, find.byKey(const Key('character-menu')));
      await _tap(tester, find.byKey(const Key('character-menu-owner')));
      await _tap(tester, find.byKey(const Key('character-owner-npc')));

      expect(characters.ownerChanges.single, (id: 'ch2', ownerUserId: null));
    });

    testWidgets('a player has no "Change player" on their sheet', (tester) async {
      await pumpRealApp(
        tester,
        location: '/characters/ch1',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(myRole: CampaignRole.player)],
          ),
          characters: FakeCharactersRepository(characters: [makeCharacterJson(status: 'Active')]),
        ),
      );

      expect(find.byKey(const Key('character-menu')), findsNothing);
    });
  });

  group('DM character list', () {
    testWidgets('cards without an owner carry the NPC badge', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/characters',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign()]),
          characters: _characters(),
        ),
      );

      expect(find.byKey(const Key('character-npc-ch1')), findsOneWidget);
      expect(find.byKey(const Key('character-npc-ch2')), findsNothing);
      expect(find.text('Player: Beto'), findsOneWidget);
    });
  });

  group('miembros', () {
    testWidgets('the 409 when promoting a player with characters to DM shows inline', (
      tester,
    ) async {
      final campaigns = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      await pumpRealApp(
        tester,
        location: '/campaigns/c1',
        fakes: AppFakes(campaigns: campaigns),
      );
      await openGeneralSection(tester, 'members');
      campaigns.error = dioError(409, data: {'status': 409, 'detail': _promoteConflict});

      await _tap(tester, find.byKey(const Key('member-menu-p2')));
      await _tap(tester, find.text('Change role'));
      await _tap(tester, find.byKey(const Key('member-role-DM')));

      expect(find.byKey(const Key('member-role-error')), findsOneWidget);
      expect(find.text(_promoteConflict), findsOneWidget);
      expect(find.text('Beto’s role'), findsOneWidget);
      expect(find.text('Role updated.'), findsNothing);
      expect(
        campaigns.campaigns.single.members.firstWhere((m) => m.userId == 'p2').role,
        CampaignRole.player,
      );
    });

    testWidgets('the 409 when transferring ownership shows inline', (tester) async {
      final campaigns = FakeCampaignsRepository(campaigns: [makeCampaign()]);
      await pumpRealApp(
        tester,
        location: '/campaigns/c1',
        fakes: AppFakes(campaigns: campaigns),
      );
      await openGeneralSection(tester, 'settings');
      campaigns.error = dioError(409, data: {'status': 409, 'detail': _promoteConflict});

      await _tap(tester, find.byKey(const Key('campaign-transfer')));
      await _tap(tester, find.byKey(const Key('transfer-submit')));

      expect(find.byKey(const Key('transfer-error')), findsOneWidget);
      expect(find.text(_promoteConflict), findsOneWidget);
      expect(find.byKey(const Key('transfer-submit')), findsOneWidget);
      expect(campaigns.campaigns.single.ownerId, 'u1');
    });
  });
}
