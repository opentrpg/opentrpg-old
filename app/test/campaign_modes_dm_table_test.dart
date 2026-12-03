import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/hp_meter.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_dnd5e/session/party_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/party_fakes.dart';
import 'campaign_modes_fixtures.dart';

void main() {
  group('DM table', () {
    testWidgets('the party shows HP, temporary HP, conditions, concentration and death', (
      tester,
    ) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: buildPartyRepository()),
      );

      expect(find.text('HP 20 / 28 (+3 temp.)'), findsOneWidget);
      expect(tester.widget<HpMeter>(find.byKey(const Key('party-hp-bar-ch1'))).temporary, 3);
      expect(find.byKey(const Key('party-condition-ch1-poisoned')), findsOneWidget);
      expect(find.text('Envenenado'), findsOneWidget);
      expect(find.byKey(const Key('party-concentration-ch1')), findsOneWidget);
      expect(find.byKey(const Key('party-death-ch2')), findsOneWidget);
      expect(find.byKey(const Key('party-death-ch1')), findsNothing);
      expect(find.text('AC 17 · Init. +2 · Perc. 11'), findsNWidgets(2));
    });

    testWidgets('the party row comes before the actions and turns blood-colored at 25 % or less', (
      tester,
    ) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(
          party: FakePartyRepository(
            members: [
              makePartyMember(),
              makePartyMember(id: 'ch2', name: 'Elara', hitPointsCurrent: 7, hitPointsMax: 28),
            ],
          ),
        ),
      );

      expect(find.byKey(const Key('party-ring-ch1')), findsOneWidget);
      final tokens = tester.element(find.byKey(const Key('party-roster'))).tokens;
      HpMeter meter(String id) => tester.widget<HpMeter>(find.byKey(Key('party-hp-bar-$id')));
      expect(meter('ch1').color, tokens.moss);
      expect(tester.getSize(find.byKey(const Key('party-hp-bar-ch1'))).height, 6);
      expect(meter('ch2').color, tokens.blood);
      Color? colorOf(String key) => tester.widget<Text>(find.byKey(Key(key))).style?.color;
      expect(colorOf('party-hp-ch2'), tokens.bloodText);
      expect(colorOf('party-hp-ch1'), isNot(tokens.bloodText));
      expect(
        tester.getTopLeft(find.byKey(const Key('party-roster'))).dy,
        lessThan(tester.getTopLeft(find.byKey(const Key('dm-action-grid'))).dy),
      );
    });

    testWidgets('the action buttons have the same size on wide screens and on phones', (
      tester,
    ) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: buildPartyRepository()),
      );
      const keys = [
        'dm-short-rest',
        'dm-long-rest',
        'dm-new-day',
        'party-grant-level',
        'dm-message',
        'dm-dice',
      ];
      Set<Size> sizes() => {for (final k in keys) tester.getSize(find.byKey(Key(k)))};

      expect(sizes().length, 1);
      expect({for (final k in keys) tester.getTopLeft(find.byKey(Key(k))).dy}.length, 2);

      tester.view.physicalSize = const Size(400, 2000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpAndSettle();
      expect(sizes().length, 1);
      expect(tester.takeException(), isNull);
    });

    testWidgets('the long rest calls party/rest for everyone', (tester) async {
      final party = buildPartyRepository();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: party),
      );

      await tapAndSettle(tester, find.byKey(const Key('dm-long-rest')));
      await tapAndSettle(tester, find.byKey(const Key('confirm-action')));

      expect(party.rests.single.kind, PartyRestKind.long);
      expect(party.rests.single.characterIds, isNull);
      expect(find.text('HP 28 / 28'), findsOneWidget);
      expect(find.text('Long rest applied to all player characters (2).'), findsOneWidget);
    });

    testWidgets('the short rest applies only to the selected members', (tester) async {
      final party = buildPartyRepository();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: party),
      );

      await tapAndSettle(tester, find.byKey(const Key('party-select-ch2')));
      expect(find.text('Short rest (1)'), findsOneWidget);
      await tapAndSettle(tester, find.byKey(const Key('dm-short-rest')));
      await tapAndSettle(tester, find.byKey(const Key('confirm-action')));

      expect(party.rests.single.kind, PartyRestKind.short);
      expect(party.rests.single.characterIds, ['ch2']);
      expect(find.text('Short rest (1)'), findsNothing);
    });

    testWidgets('the new day calls party/new-day for the selected members', (tester) async {
      final party = buildPartyRepository();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: party),
      );

      await tapAndSettle(tester, find.byKey(const Key('party-select-ch2')));
      await tapAndSettle(tester, find.byKey(const Key('dm-new-day')));
      expect(
        find.text(
          'Start a new day for Elara? Resources that recover at dawn or each day come back.',
        ),
        findsOneWidget,
      );
      await tapAndSettle(tester, find.byKey(const Key('confirm-action')));

      expect(party.newDays.single, ['ch2']);
      expect(party.rests, isEmpty);
      expect(find.text('New day (1)'), findsNothing);
    });
  });
}
