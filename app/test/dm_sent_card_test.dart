import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/session/data/models.dart';
import 'package:opentrpg_dnd5e/session/level_grant.dart';

import 'campaign_modes_fixtures.dart';
import 'helpers/app_pump.dart';
import 'helpers/arrow_text.dart';
import 'helpers/fake_realtime_hub.dart';
import 'helpers/party_fakes.dart';

DateTime _today(int hour, int minute) {
  final now = DateTime.now();
  return DateTime(now.year, now.month, now.day, hour, minute).toUtc();
}

LevelGrant _grant({DateTime? seenAt, DateTime? completedAt}) => LevelGrant(
  id: 'g1',
  characterId: 'ch1',
  characterName: 'Thorin',
  level: 4,
  grantedAt: _today(11, 3),
  seenAt: seenAt,
  completedAt: completedAt,
);

DirectMessage _message({DateTime? readAt}) => DirectMessage(
  id: 'm1',
  campaignId: 'c1',
  characterId: 'ch2',
  characterName: 'Elara',
  body: 'Psst.',
  sentAt: _today(11, 5),
  readAt: readAt,
);

void main() {
  group('Sent to the table', () {
    Future<({FakePartyRepository party, FakeMessagesRepository messages, FakeRealtimeHub hub})>
    pump(
      WidgetTester tester, {
      List<LevelGrant> grants = const [],
      List<DirectMessage>? sent,
    }) async {
      final party = buildPartyRepository()..levelGrantList = [...grants];
      final messages = FakeMessagesRepository(messages: sent ?? const []);
      final hub = FakeRealtimeHub();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        realtime: hub,
        fakes: buildCampaignFakes(role: CampaignRole.dm, party: party, messages: messages),
      );
      await tester.ensureVisible(find.byKey(const Key('dm-sent')));
      await tester.pumpAndSettle();
      return (party: party, messages: messages, hub: hub);
    }

    testWidgets('lists levels and secret messages newest first with their delivery state', (
      tester,
    ) async {
      await pump(
        tester,
        grants: [_grant(seenAt: _today(11, 3), completedAt: _today(11, 4))],
        sent: [_message(readAt: _today(11, 5))],
      );

      expect(find.text('Sent to the table'), findsOneWidget);
      expect(findArrowText('Level 4 → Thorin'), findsOneWidget);
      expect(findArrowText('Secret message → Elara'), findsOneWidget);
      expect(find.text('Sent 11:03 · Seen 11:03 · Completed 11:04'), findsOneWidget);
      expect(find.text('Sent 11:05 · Read 11:05'), findsOneWidget);
      final message = tester.getTopLeft(find.byKey(const Key('dm-sent-message:m1'))).dy;
      final level = tester.getTopLeft(find.byKey(const Key('dm-sent-level:g1'))).dy;
      expect(message, lessThan(level));
    });

    testWidgets('updates live when the player sees the level or reads the message', (tester) async {
      final (:party, :messages, :hub) = await pump(tester, grants: [_grant()], sent: [_message()]);
      expect(find.text('Sent 11:03'), findsOneWidget);
      expect(find.text('Sent 11:05'), findsOneWidget);

      party.levelGrantList = [_grant(seenAt: _today(11, 4))];
      hub.emitJson({'type': 'levelUp.seen', 'campaignId': 'c1', 'characterId': 'ch1'});
      messages.messages[0] = _message(readAt: _today(11, 6));
      hub.emitJson({'type': 'message.read', 'campaignId': 'c1', 'entityId': 'm1'});
      await tester.pumpAndSettle();

      expect(find.text('Sent 11:03 · Seen 11:04'), findsOneWidget);
      expect(find.text('Sent 11:05 · Read 11:06'), findsOneWidget);
    });

    testWidgets('says what will show up while nothing was sent', (tester) async {
      await pump(tester);

      expect(find.text('Levels and secret messages you send show up here.'), findsOneWidget);
    });
  });
}
