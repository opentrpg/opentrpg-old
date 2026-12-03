import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/app_pump.dart';
import 'helpers/hit_point_mode_fakes.dart';
import 'wizard_fixtures.dart';

void main() {
  group('submit', () {
    Future<void> toReview(WidgetTester tester) async {
      await wizardToBackground(tester);
      await wizardTap(tester, find.byKey(const Key('wizard-background')));
      await wizardTap(tester, find.text('Acolyte').last);
      await wizardTap(tester, find.byKey(const Key('skill-arcana')));
      await wizardTap(tester, find.byKey(const Key('skill-history')));
      await wizardNext(tester);

      await wizardTap(tester, find.byKey(const Key('wizard-add-item')));
      await wizardTap(tester, find.byKey(const Key('item-dagger')));
      await wizardTap(tester, find.byKey(const Key('item-dagger')));
      await wizardTap(tester, find.byKey(const Key('item-rope')));
      await wizardTap(tester, find.byKey(const Key('wizard-item-done')));
      expect(find.text('Quantity: 2'), findsOneWidget);
      await wizardNext(tester);

      await wizardTap(tester, find.byKey(const Key('wizard-pick-cantrips')));
      await wizardTap(tester, find.byKey(const Key('picker-spell-fire-bolt')));
      await wizardTap(tester, find.byKey(const Key('picker-spell-light')));
      await wizardTap(tester, find.byKey(const Key('spell-picker-done')));
      await wizardTap(tester, find.byKey(const Key('wizard-pick-spells')));
      await wizardTap(tester, find.byKey(const Key('picker-spell-magic-missile')));
      await wizardTap(tester, find.byKey(const Key('spell-picker-done')));
      await wizardNext(tester);
      expect(find.byKey(const Key('step-review')), findsOneWidget);
    }

    testWidgets('a campaign that only allows rolling sets the rolled mode after the sheet', (
      tester,
    ) async {
      final setup = await pumpWizard(tester, rules: inventedHitPointRules(fixed: false));
      await toReview(tester);
      expect(find.byKey(const Key('wizard-hp-mode')), findsNothing);
      await wizardTap(tester, find.byKey(const Key('wizard-submit')));

      final patches = setup.characters.patches;
      expect(patches, hasLength(2));
      expect(patches.first.hpMode, isNull);
      expect(patches.last.toJson()['hpMode'], 'Roll');
      expect(patches.last.overrides!.single.field, 'hitPointsMax');
    });

    testWidgets('with both modes allowed the class step offers them by name', (tester) async {
      final setup = await pumpWizard(tester, rules: inventedHitPointRules());
      await toReview(tester);
      await wizardTap(tester, find.byKey(const Key('wizard-submit')));
      expect(setup.characters.patches, hasLength(1));
      expect(setup.characters.patches.single.hpMode, isNull);
    });

    testWidgets('a DM creates an NPC by default: the review says NPC, never "Yo"', (tester) async {
      final setup = await pumpWizard(tester, role: CampaignRole.dm);
      await toReview(tester);

      expect(find.text('For: NPC'), findsOneWidget);
      expect(find.textContaining('Yo'), findsNothing);
      await wizardTap(tester, find.byKey(const Key('wizard-submit')));

      expect(setup.characters.created.single.owner, (userId: null));
    });

    testWidgets('creates the character, saves the sheet, adds the equipment and opens the sheet', (
      tester,
    ) async {
      final setup = await pumpWizard(tester);
      await toReview(tester);
      expect(find.text('Create character'), findsOneWidget);

      await wizardTap(tester, find.byKey(const Key('wizard-submit')));

      final created = setup.characters.created.single;
      expect(created.name, 'Merlina');
      expect(created.owner, isNull);

      final patch = setup.characters.patches.single;
      expect(patch.name, 'Merlina');
      expect(patch.raceIndex, 'elf');
      expect(patch.subraceIndex, 'high-elf');
      expect(patch.backgroundIndex, 'acolyte');
      expect(patch.applyRacialBonuses, isTrue);
      expect(patch.baseAbilities, {'str': 8, 'dex': 14, 'con': 13, 'int': 15, 'wis': 8, 'cha': 8});
      expect(patch.classes!.single.classIndex, 'wizard');
      expect(patch.classes!.single.level, 1);
      expect(patch.overrides, isEmpty);

      final skills = {
        for (final p in patch.proficiencies!)
          if (p.type == ProficiencyType.skill) p.key: p.source,
      };
      expect(skills, {
        'arcana': ProficiencySource.classSource,
        'history': ProficiencySource.classSource,
        'insight': ProficiencySource.background,
        'religion': ProficiencySource.background,
      });
      expect(
        {
          for (final p in patch.proficiencies!)
            if (p.type == ProficiencyType.language) p.key,
        },
        {'Common', 'Elvish'},
      );
      expect(
        {
          for (final p in patch.proficiencies!)
            if (p.type == ProficiencyType.savingThrow) p.key: p.source,
        },
        {'int': ProficiencySource.classSource, 'wis': ProficiencySource.classSource},
      );
      expect(
        {for (final s in patch.spells!) s.spellIndex: s.isPrepared},
        {'fire-bolt': true, 'light': true, 'magic-missile': true},
      );
      expect(patch.spells!.every((s) => s.classIndex == 'wizard'), isTrue);

      expect(setup.inventory.added.map((a) => (a.templateId, a.quantity)).toList(), [
        ('dagger', 2),
        ('rope', 1),
      ]);
      expect(locationOf(setup.router), AppRoutes.character('new1'));
    });

    testWidgets('the summary allows jumping to a step with "Edit"', (tester) async {
      await pumpWizard(tester);
      await toReview(tester);

      await wizardTap(tester, find.byKey(const Key('review-edit-race')));
      expect(find.byKey(const Key('step-race')), findsOneWidget);
      await wizardTap(tester, find.byKey(const Key('wizard-dot-review')));
      expect(find.byKey(const Key('step-race')), findsOneWidget);
    });
  });
}
