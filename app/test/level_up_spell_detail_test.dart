import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart' show SpellDetail;
import 'package:opentrpg_dnd5e/catalog/ui/catalog_detail_links.dart';
import 'package:opentrpg_dnd5e/catalog/ui/spell_detail_page.dart';

import 'helpers/catalog_fakes.dart';
import 'level_up_plans_fixtures.dart';
import 'level_up_fixtures.dart';

void main() {
  group('Phase 26: spell detail', () {
    testWidgets('a spell option opens its detail without choosing it', (tester) async {
      await pumpLevelUp(
        tester,
        plan: levelUpPlanJson(
          targetLevel: 4,
          classLevel: 4,
          choices: [
            levelUpChoiceJson(
              'conjuros',
              'Conjuros',
              'SpellsKnown',
              options: [levelUpOptionJson('magic-missile', 'Magic Missile', spellLevel: 1)],
            ),
          ],
        ),
        character: levelUpCharacterJson(pendingLevelUpTo: 4),
        catalog: FakeCatalogRepository(
          spellDetails: const {
            'magic-missile': SpellDetail(
              index: 'magic-missile',
              name: 'Magic Missile',
              level: 1,
              description: ['You create three glowing darts of magical force.'],
            ),
          },
        ),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '5');
      await levelUpNext(tester);

      expect(find.byKey(const Key('detail-spell-magic-missile')), findsOneWidget);
      await levelUpTapKey(tester, 'detail-spell-magic-missile');
      expect(find.byType(SpellDetailPage), findsOneWidget);
      expect(find.text('You create three glowing darts of magical force.'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(SpellDetailPage), findsNothing);
      expect(
        find.descendant(
          of: find.byKey(const Key('levelup-option-conjuros-magic-missile')),
          matching: find.byIcon(Icons.check_circle),
        ),
        findsNothing,
      );
    });

    testWidgets('an option that is not a spell (feat) has no detail button', (tester) async {
      await pumpLevelUp(
        tester,
        plan: improvementLevelUpPlan(),
        character: levelUpCharacterJson(pendingLevelUpTo: 4),
      );
      await levelUpNext(tester);
      await levelUpWriteHp(tester, '5');
      await levelUpNext(tester);

      await levelUpTapKey(tester, 'levelup-tab-feat');
      expect(find.byKey(const Key('levelup-option-asi-sturdy')), findsOneWidget);
      expect(find.byType(DetailInfoButton), findsNothing);
    });
  });
}
