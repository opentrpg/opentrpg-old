import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('change requests', () {
    testWidgets('the DM approves and the request leaves the pending list', (tester) async {
      final repository = FakeCharactersRepository(
        isDm: true,
        characters: [makeCharacterJson(status: 'Active')],
        requests: [
          makeChangeRequest(
            payload: {
              'name': 'Thorin II',
              'baseAbilities': {'str': 17, 'dex': 14, 'con': 13, 'int': 10, 'wis': 12, 'cha': 8},
              'copperPieces': 2050,
            },
            before: {
              'name': 'Thorin',
              'baseAbilities': {'str': 15, 'dex': 14, 'con': 13, 'int': 10, 'wis': 12, 'cha': 8},
              'copperPieces': 50,
            },
          ),
        ],
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/campaigns/c1/change-requests',
        role: CampaignRole.dm,
      );

      expect(find.byKey(const Key('change-request-cr1')), findsOneWidget);
      expect(find.textContaining('Sheet edit · Pending'), findsOneWidget);
      await tester.tap(find.byKey(const Key('change-request-tile-cr1')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('change-field-table')), findsOneWidget);
      expect(find.byKey(const Key('change-before-Name')), findsOneWidget);
      expect(find.text('Thorin'), findsWidgets);
      expect(find.text('Thorin II'), findsOneWidget);
      expect(find.text('15 (+2)'), findsOneWidget);
      expect(find.text('17 (+3)'), findsOneWidget);
      expect(find.text('0.5 gp'), findsOneWidget);
      expect(find.text('20.5 gp'), findsOneWidget);

      await tester.tap(find.byKey(const Key('approve-cr1')));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('comment-field')), 'Aprobado');
      await tester.tap(find.byKey(const Key('comment-submit')));
      await tester.pumpAndSettle();

      expect(repository.approvals.single, (id: 'cr1', comment: 'Aprobado'));
      expect(find.text('Request approved.'), findsOneWidget);
      expect(find.byKey(const Key('change-request-cr1')), findsNothing);
      expect(find.text('There are no requests in this list'), findsOneWidget);

      await tester.tap(find.byKey(const Key('filter-Approved')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('change-request-cr1')), findsOneWidget);
    });

    testWidgets('rejecting requires a comment', (tester) async {
      final repository = FakeCharactersRepository(
        isDm: true,
        characters: [makeCharacterJson(status: 'Active')],
        requests: [makeChangeRequest()],
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/campaigns/c1/change-requests',
        role: CampaignRole.dm,
      );

      await tester.tap(find.byKey(const Key('reject-cr1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('comment-submit')));
      await tester.pumpAndSettle();
      expect(find.text('Enter a comment'), findsOneWidget);
      expect(repository.rejections, isEmpty);

      await tester.enterText(find.byKey(const Key('comment-field')), 'Demasiado fuerte');
      await tester.tap(find.byKey(const Key('comment-submit')));
      await tester.pumpAndSettle();

      expect(repository.rejections.single, (id: 'cr1', comment: 'Demasiado fuerte'));
      expect(find.text('Request rejected.'), findsOneWidget);
      expect(find.byKey(const Key('change-request-cr1')), findsNothing);
    });

    testWidgets('the requester can only cancel their own', (tester) async {
      final repository = FakeCharactersRepository(
        characters: [makeCharacterJson(status: 'Active')],
        requests: [makeChangeRequest(requestedByUserId: 'u1')],
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/campaigns/c1/change-requests',
      );

      expect(find.byKey(const Key('approve-cr1')), findsNothing);
      expect(find.byKey(const Key('reject-cr1')), findsNothing);
      await tester.tap(find.byKey(const Key('cancel-cr1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('confirm-action')));
      await tester.pumpAndSettle();

      expect(repository.cancellations, ['cr1']);
      expect(find.text('Request cancelled.'), findsOneWidget);
      expect(find.byKey(const Key('change-request-cr1')), findsNothing);
    });

    testWidgets('a 409 on approve is explained and refreshes the list', (tester) async {
      final repository = FakeCharactersRepository(
        isDm: true,
        characters: [makeCharacterJson(status: 'Active')],
        requests: [makeChangeRequest()],
      );
      await pumpCharactersApp(
        tester,
        characters: repository,
        location: '/campaigns/c1/change-requests',
        role: CampaignRole.dm,
      );
      repository.requests[0] = makeChangeRequest(status: 'Approved');

      await tester.tap(find.byKey(const Key('approve-cr1')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('comment-submit')));
      await tester.pumpAndSettle();

      expect(find.text('The request is no longer pending.'), findsOneWidget);
      expect(find.byKey(const Key('change-request-cr1')), findsNothing);
    });
  });
}
