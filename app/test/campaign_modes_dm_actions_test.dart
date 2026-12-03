import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/party_fakes.dart';
import 'campaign_modes_fixtures.dart';

void main() {
  group('DM table actions', () {
    testWidgets('quick damage calls party/adjust and updates the row', (tester) async {
      final party = buildPartyRepository();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: party),
      );

      await tapAndSettle(tester, find.byKey(const Key('party-member-ch1')));
      expect(find.byKey(const Key('dm-character-sheet')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('dm-amount')), '5');
      await tester.pump();
      await tapAndSettle(tester, find.byKey(const Key('dm-damage')));

      final adjustment = party.adjustments.single.single;
      expect(adjustment.characterId, 'ch1');
      expect(adjustment.hitPointsDelta, -5);
      expect(adjustment.toJson(), {'characterId': 'ch1', 'hitPointsDelta': -5});
      expect(find.byKey(const Key('dm-sheet-hp')), findsOneWidget);
      expect(find.text('HP 18 / 28'), findsWidgets);
    });

    testWidgets(
      'damage to a concentrating character asks for the save and "No" ends the concentration',
      (tester) async {
        final party = buildPartyRepository()
          ..nextDamage = [
            const DamageOutcome(
              characterId: 'ch1',
              damage: 20,
              hitPointsCurrent: 3,
              concentratingOn: 'bless',
              concentrationCheckDc: 10,
            ),
          ];
        final characters = FakeCharactersRepository(
          characters: [makeCharacterJson(status: 'Active', concentratingOnSpellIndex: 'bless')],
        );
        final fakes = AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.dm)]),
          party: party,
          characters: characters,
        );
        await pumpRealApp(tester, location: '/campaigns/c1/dm', fakes: fakes);

        await tapAndSettle(tester, find.byKey(const Key('party-member-ch1')));
        await tester.enterText(find.byKey(const Key('dm-amount')), '20');
        await tester.pump();
        await tapAndSettle(tester, find.byKey(const Key('dm-damage')));

        expect(find.text('Concentración de Thorin'), findsOneWidget);
        expect(
          find.textContaining('¿Superaste la salvación de Constitución (CD 10)?'),
          findsOneWidget,
        );
        await tapAndSettle(tester, find.byKey(const Key('concentration-save-no')));
        expect(characters.concentrationCalls, [null]);
        expect(find.text('Thorin: Pierdes la concentración en Bless.'), findsOneWidget);
      },
    );

    testWidgets('when the concentration ends by itself the DM only gets the notice', (
      tester,
    ) async {
      final party = buildPartyRepository()
        ..nextDamage = [
          const DamageOutcome(
            characterId: 'ch1',
            damage: 40,
            concentratingOn: 'bless',
            concentrationEnded: true,
          ),
        ];
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: party),
      );
      await tapAndSettle(tester, find.byKey(const Key('party-member-ch1')));
      await tester.enterText(find.byKey(const Key('dm-amount')), '40');
      await tester.pump();
      await tapAndSettle(tester, find.byKey(const Key('dm-damage')));

      expect(find.byKey(const Key('concentration-save-dialog')), findsNothing);
      expect(find.text('Thorin: Pierdes la concentración en Bless.'), findsOneWidget);
    });

    testWidgets('conditions are added and removed with party/adjust', (tester) async {
      final party = buildPartyRepository();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: party),
      );

      await tapAndSettle(tester, find.byKey(const Key('party-member-ch1')));
      await tapAndSettle(tester, find.byKey(const Key('dm-condition-add')));
      await tapAndSettle(tester, find.byKey(const Key('pick-condition-prone')));
      expect(party.adjustments.last.single.addConditions!.single.index, 'prone');
      expect(find.byKey(const Key('dm-condition-prone')), findsOneWidget);

      final chip = find.byKey(const Key('dm-condition-poisoned'));
      await tapAndSettle(tester, find.descendant(of: chip, matching: find.byIcon(Icons.clear)));
      expect(party.adjustments.last.single.removeConditions, ['poisoned']);
      expect(find.byKey(const Key('dm-condition-poisoned')), findsNothing);
    });

    testWidgets('maximum HP is overridden from the quick sheet', (tester) async {
      final party = buildPartyRepository();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: party),
      );

      await tapAndSettle(tester, find.byKey(const Key('party-member-ch1')));
      await tapAndSettle(tester, find.byKey(const Key('dm-hp-max')));
      await tester.enterText(find.byKey(const Key('number-field')), '30');
      await tapAndSettle(tester, find.byKey(const Key('number-confirm')));

      expect(party.adjustments.single.single.hitPointsMax, 30);
    });

    testWidgets('the secret message is sent to the chosen characters', (tester) async {
      final messages = FakeMessagesRepository();
      await pumpRealApp(
        tester,
        location: '/campaigns/c1/dm',
        fakes: buildCampaignFakes(party: buildPartyRepository(), messages: messages),
      );

      await tapAndSettle(tester, find.byKey(const Key('party-select-ch2')));
      await tapAndSettle(tester, find.byKey(const Key('dm-message')));
      expect(
        tester.widget<CheckboxListTile>(find.byKey(const Key('message-target-ch2'))).value,
        isTrue,
      );
      await tester.enterText(find.byKey(const Key('message-body')), 'Notas un frío extraño.');
      await tester.pump();
      await tapAndSettle(tester, find.byKey(const Key('message-send')));

      expect(messages.sent.single.characterIds, ['ch2']);
      expect(messages.sent.single.body, 'Notas un frío extraño.');
      expect(find.text('Mensaje enviado.'), findsOneWidget);
    });
  });
}
