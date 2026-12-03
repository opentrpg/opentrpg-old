import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/party_fakes.dart';
import 'rest_requests_fixtures.dart';

void main() {
  group('DM table · grant level', () {
    testWidgets('to the selection, with confirmation', (tester) async {
      final party = FakePartyRepository(
        members: [
          makePartyMember(),
          makePartyMember(id: 'ch2', name: 'Elara', ownerUserId: 'p2', classIndex: 'wizard'),
        ],
      );
      await pumpDmTable(tester, party: party);

      await tapKeyAndSettle(tester, 'party-select-ch1');
      expect(find.text('Conceder nivel (1)'), findsOneWidget);
      await tapKeyAndSettle(tester, 'party-grant-level');
      expect(find.textContaining('¿Conceder el siguiente nivel a Thorin?'), findsOneWidget);
      expect(party.grants, isEmpty);
      await tapKeyAndSettle(tester, 'confirm-action');

      expect(party.grants, [
        ['ch1'],
      ]);
      expect(find.byKey(const Key('party-levelup-ch1')), findsOneWidget);
      expect(find.text('Level 4'), findsOneWidget);
      expect(find.byKey(const Key('party-levelup-ch2')), findsNothing);
    });

    testWidgets('without a selection it goes to the whole party and can be cancelled', (
      tester,
    ) async {
      final party = FakePartyRepository(
        members: [
          makePartyMember(),
          makePartyMember(id: 'ch2', name: 'Elara', ownerUserId: 'p2', classIndex: 'wizard'),
        ],
      );
      await pumpDmTable(tester, party: party);

      await tapKeyAndSettle(tester, 'party-grant-level');
      await tester.tap(find.text('Cancelar'));
      await tester.pumpAndSettle();
      expect(party.grants, isEmpty);

      await tapKeyAndSettle(tester, 'party-grant-level');
      expect(find.textContaining('¿Conceder el siguiente nivel a todo el grupo?'), findsOneWidget);
      await tapKeyAndSettle(tester, 'confirm-action');

      expect(party.grants, [null]);
      expect(find.byKey(const Key('party-levelup-ch1')), findsOneWidget);
      expect(find.byKey(const Key('party-levelup-ch2')), findsOneWidget);
    });

    testWidgets(
      'the roster marks the granted level ("Level N") and the requested rest by its kind',
      (tester) async {
        final party = FakePartyRepository(
          members: [
            makePartyMember(
              pendingLevelUpTo: 4,
              pendingRest: const PendingRest(id: 'rr1', kind: RestKind.long),
            ),
            makePartyMember(
              id: 'ch2',
              name: 'Elara',
              ownerUserId: 'p2',
              pendingRest: const PendingRest(id: 'rr2', kind: RestKind.short),
            ),
            makePartyMember(id: 'ch3', name: 'Bram', ownerUserId: 'p3'),
          ],
        );
        await pumpDmTable(tester, party: party);

        Finder inChip(String key, Finder matching) =>
            find.descendant(of: find.byKey(Key(key)), matching: matching);
        expect(inChip('party-levelup-ch1', find.text('Level 4')), findsOneWidget);
        expect(inChip('party-levelup-ch1', find.byType(AppIcon)), findsOneWidget);
        expect(inChip('party-rest-ch1', find.text('Long rest')), findsOneWidget);
        expect(
          tester.widget<AppIcon>(inChip('party-rest-ch1', find.byType(AppIcon))).icon,
          AppIcons.moon,
        );
        expect(inChip('party-rest-ch2', find.text('Short rest')), findsOneWidget);
        expect(
          tester.widget<AppIcon>(inChip('party-rest-ch2', find.byType(AppIcon))).icon,
          AppIcons.campfire,
        );
        expect(find.text('Zz'), findsNothing);
        expect(find.textContaining('↑'), findsNothing);
        expect(find.byKey(const Key('party-levelup-ch3')), findsNothing);
        expect(find.byKey(const Key('party-rest-ch3')), findsNothing);
      },
    );
  });
}
