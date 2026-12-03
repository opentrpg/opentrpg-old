import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' show SpellDetail;
import 'package:opentrpg_dnd5e/catalog/ui/spell_detail_page.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'spell_preparation_fixtures.dart';

void main() {
  group('category icons', () {
    testWidgets('the Spells tab shows the icon of each spell', (tester) async {
      final characters = FakeCharactersRepository(
        characters: [
          prepareCleric(
            spells: [
              {
                'spellIndex': 'cure-wounds',
                'classIndex': 'cleric',
                'isPrepared': true,
                'alwaysPrepared': false,
                'category': 'Healing',
                'spellName': 'Cure Wounds',
                'spellLevel': 1,
              },
            ],
          ),
        ],
      );
      final fakes = AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        characters: characters,
      );
      await pumpRealApp(tester, location: '/characters/ch1', fakes: fakes);
      await openDetailTab(tester, 'tab-spells');

      expect(
        find.descendant(
          of: find.byKey(const Key('spell-cure-wounds')),
          matching: find.byKey(const Key('spell-category-Healing')),
        ),
        findsOneWidget,
      );
    });
  });

  group('spell detail', () {
    testWidgets('the button of a row opens the detail without checking it', (tester) async {
      await pumpPrepare(
        tester,
        preparation: makePreparationJson(max: 2, prepared: const []),
        catalog: FakeCatalogRepository(
          spellDetails: const {
            'bless': SpellDetail(
              index: 'bless',
              name: 'Bless',
              level: 1,
              description: ['You bless up to three creatures of your choice within range.'],
            ),
          },
        ),
      );
      expect(find.text('0 of 2'), findsOneWidget);

      await tapPrepareKey(tester, 'detail-spell-bless');
      expect(find.byType(SpellDetailPage), findsOneWidget);
      expect(
        find.text('You bless up to three creatures of your choice within range.'),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SpellDetailPage), findsNothing);
      expect(find.text('0 of 2'), findsOneWidget);
      expect(prepareBox(tester, 'prepare-spell-bless').value, isFalse);
    });

    testWidgets('the detail button and the checkbox share the vertical center', (tester) async {
      await pumpPrepare(
        tester,
        preparation: makePreparationJson(max: 2, prepared: const ['bless']),
      );
      final row = find.byKey(const Key('prepare-spell-bless'));
      final info = tester.getCenter(find.byKey(const Key('detail-spell-bless')));
      final box = tester.getCenter(find.descendant(of: row, matching: find.byType(Checkbox)));
      expect(info.dy, moreOrLessEquals(box.dy, epsilon: 0.5));
      expect(info.dx, lessThan(box.dx));
    });
  });
}
