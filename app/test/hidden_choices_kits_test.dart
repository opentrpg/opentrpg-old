import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/characters/data/character_wizard_controller.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';
import 'hidden_choices_kit_fixtures.dart';
import 'grant_group_fixtures.dart';
import 'hidden_choices_fixtures.dart';

void main() {
  group('proficient kits', () {
    test('proficientOnly is read and defaults to false', () {
      final pick = StartingCategoryPick.fromJson({
        'category': 'artisans-tools',
        'name': "Artisan's tools",
        'choose': 1,
        'proficientOnly': true,
      });
      expect(pick.proficientOnly, isTrue);
      expect(
        StartingCategoryPick.fromJson({'category': 'martial-weapons', 'name': 'x'}).proficientOnly,
        isFalse,
      );
      final detail = ClassDetail.fromJson({
        'index': 'rogue',
        'name': 'Rogue',
        'levels': [
          {'level': 1},
        ],
        'toolProficiencies': ['thieves-tools'],
      });
      expect(detail.toolProficiencies, ['thieves-tools']);
      expect(
        Background.fromJson({
          'index': 'x',
          'name': 'X',
          'choices': choicesJson(
            tools: [
              groupJson('kit', fixed: ['disguise-kit']),
            ],
          ),
        }).choices.fixedTools,
        ['disguise-kit'],
      );
    });

    test(
      'only the kits the character is proficient with are offered (class, background and choices)',
      () {
        final plain = WizardState(classDetail: hiddenFighter());
        expect(plain.toolProficiencyIndexes, isEmpty);
        expect(plain.offeredCategoryItems(kitPick, toolsCategory.items), isEmpty);
        expect(
          plain.offeredCategoryItems(
            const StartingCategoryPick(category: 'artisans-tools', name: 'x'),
            toolsCategory.items,
          ),
          toolsCategory.items,
          reason: 'without proficientOnly everything is offered',
        );

        final withClass = plain.copyWith(classDetail: hiddenFighter(tools: ['smiths-tools']));
        expect(withClass.offeredCategoryItems(kitPick, toolsCategory.items).map((i) => i.index), [
          'smiths-tools',
        ]);

        final withBackground = plain.copyWith(
          background: Background(
            index: 'guild',
            name: 'Guild',
            choices: OriginChoiceSpec.fromJson(
              choicesJson(
                tools: [
                  groupJson('kit', fixed: ['brewers-supplies']),
                ],
              ),
            ),
          ),
        );
        expect(withBackground.toolProficiencyIndexes, {'brewers-supplies'});

        final withPick = plain.copyWith(
          originPlan: OriginChoices.fromJson(
            makeOriginChoicesJson([
              makeOriginChoiceJson(
                key: 'background.tools',
                kind: 'Tool',
                source: 'background',
                options: [
                  hiddenOption('smiths-tools', "Smith's"),
                  hiddenOption('brewers-supplies', "Brewer's"),
                ],
              ),
              makeOriginChoiceJson(
                key: 'race.tools',
                kind: 'Tool',
                freeText: true,
                options: const [],
              ),
            ]),
          ),
          originAnswers: {
            'background.tools': const OriginAnswer(picks: ['smiths-tools']),
            'race.tools': const OriginAnswer(picks: ['brewers-supplies']),
          },
        );
        expect(withPick.toolProficiencyIndexes, {
          'smiths-tools',
        }, reason: 'a free text is not an index');
      },
    );

    test('a chosen kit that stops being proficient is discarded', () {
      final state = WizardState(
        classDetail: hiddenFighter(),
        background: Background(
          index: 'guild',
          name: 'Guild',
          choices: OriginChoiceSpec.fromJson(
            choicesJson(
              tools: [
                groupJson('kit', fixed: ['smiths-tools']),
              ],
            ),
          ),
        ),
        equipmentOptions: const {
          0: {0},
        },
        categoryPicks: {
          '0-0-0': [toolsCategory.items[1]],
        },
      );
      expect(state.isChoiceComplete(0), isTrue);
      expect(state.startingLines.map((l) => l.templateId), ['t-smith']);

      final changed = state.copyWith(
        background: const Background(index: 'acolyte', name: 'Acolyte'),
      );
      expect(changed.prunedCategoryPicks, isEmpty);
      expect(changed.isChoiceComplete(0), isFalse);
      expect(changed.startingLines, isEmpty);
    });

    testWidgets('without proficiency the picker says so instead of listing', (tester) async {
      await hiddenToEquipment(tester);
      await hiddenTap(tester, find.byKey(const Key('equipment-option-0-0')));
      expect(find.byKey(const Key('equipment-category-picker')), findsOneWidget);
      expect(find.text('You are not proficient with any kit yet.'), findsOneWidget);
      expect(find.byKey(const Key('equipment-category-item-smiths-tools')), findsNothing);
    });

    testWidgets('with proficiency only those kits are listed', (tester) async {
      await hiddenToEquipment(tester, tools: ['smiths-tools']);
      await hiddenTap(tester, find.byKey(const Key('equipment-option-0-0')));
      expect(find.byKey(const Key('equipment-category-item-smiths-tools')), findsOneWidget);
      expect(find.byKey(const Key('equipment-category-item-brewers-supplies')), findsNothing);
      expect(find.text('You are not proficient with any kit yet.'), findsNothing);
    });
  });
}
