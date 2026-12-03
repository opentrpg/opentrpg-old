import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';

const _player = '/campaigns/c1/player';

Map<String, dynamic> _wizard({String id = 'ch1', String name = 'Thorin', int? level}) =>
    makeCharacterJson(
      id: id,
      name: name,
      status: 'Active',
      combat: makeCombatJson(),
      pendingLevelUpTo: level,
      spellPreparationPending: level == null,
      spellPreparationReason: level == null ? 'LongRest' : null,
    );

Future<FakeMessagesRepository> _pump(
  WidgetTester tester, {
  SharedPreferences? prefs,
  List<Map<String, dynamic>>? characters,
}) async {
  final messages = FakeMessagesRepository(messages: [makeMessage(characterName: 'Thorin')]);
  final repository = FakeCharactersRepository(
    characters: characters ?? [_wizard(level: 3), _wizard(id: 'ch2', name: 'Elara')],
  );
  repository.preparations['ch2'] = makePreparationJson();
  await pumpRealApp(
    tester,
    location: _player,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
      characters: repository,
      messages: messages,
    ),
    overrides: [if (prefs != null) localPreferencesProvider.overrideWithValue(prefs)],
  );
  return messages;
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key(key)));
  await tester.pumpAndSettle();
}

String _badge(WidgetTester tester) {
  final badge = tester.widget<Badge>(find.byKey(const Key('nav-player-badge')));
  return badge.isLabelVisible ? (badge.label! as Text).data! : '';
}

void main() {
  group('To do', () {
    testWidgets('lists what waits for every own character and never opens it by itself', (
      tester,
    ) async {
      await _pump(tester);
      expect(find.byKey(const Key('todo-tray')), findsOneWidget);
      expect(find.text('Level up to 3'), findsOneWidget);
      expect(find.text('Thorin'), findsWidgets);
      expect(find.text('Prepare your spells'), findsOneWidget);
      expect(find.text('Elara'), findsOneWidget);
      expect(find.text('Secret message'), findsOneWidget);
      expect(find.text('Thorin · unread'), findsOneWidget);
      expect(_badge(tester), '3');
    });

    testWidgets('Open goes where the item says, marks it seen and the row stays until done', (
      tester,
    ) async {
      await _pump(tester);
      await _tap(tester, 'todo-open-prepare-spells:ch2');
      expect(find.byKey(const Key('prepare-spells')), findsOneWidget);
      await _tap(tester, 'wizard-close');

      expect(find.byKey(const Key('todo-prepare-spells:ch2')), findsOneWidget);
      expect(_badge(tester), '2');
    });

    testWidgets('a secret message opens in place and leaves To do once read', (tester) async {
      final messages = await _pump(tester, characters: [_wizard(level: 3)]);
      await _tap(tester, 'todo-open-message:m1');
      expect(find.byKey(const Key('message-body-view')), findsOneWidget);
      expect(messages.marked, ['m1']);
      await _tap(tester, 'message-close');

      expect(find.byKey(const Key('todo-message:m1')), findsNothing);
      expect(_badge(tester), '1');
    });

    testWidgets('folding is remembered on the device', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      await _pump(tester, prefs: prefs);
      await _tap(tester, 'todo-fold');
      expect(find.byKey(const Key('todo-level-up:ch1:3')), findsNothing);
      expect(find.text('Show 3'), findsOneWidget);

      await _pump(tester, prefs: prefs);
      expect(find.byKey(const Key('todo-tray')), findsOneWidget);
      expect(find.byKey(const Key('todo-level-up:ch1:3')), findsNothing);
      await _tap(tester, 'todo-fold');
      expect(find.byKey(const Key('todo-level-up:ch1:3')), findsOneWidget);
    });
  });
}
