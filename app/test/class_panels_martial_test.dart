import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/feature_detail_page.dart';

import 'helpers/catalog_fakes.dart';
import 'class_panels_fixtures.dart';

void main() {
  testWidgets('fighter: Second Wind spends the resource and heals 1d10 + level', (tester) async {
    final repo = repoClassPanels(
      'fighter',
      3,
      hp: 10,
      resources: [
        resourceClassPanels('f1', 'second-wind', 'Second Wind', 1),
        resourceClassPanels('f2', 'action-surge', 'Action Surge', 1),
      ],
    );
    await pumpClassPanels(tester, characters: repo, face: 5);
    expect(find.byKey(const Key('class-panel-fighter')), findsOneWidget);
    expect(find.byKey(const Key('fighter-indomitable-locked')), findsOneWidget);

    await tapClassPanels(tester, 'fighter-second-wind');
    expect(repo.resourceSpends, [(id: 'f1', amount: 1)]);
    expect(repo.combatPatches.single.hitPointsCurrent, 18);
    expect(find.text('18 / 28'), findsOneWidget);
    expect(find.textContaining('Recuperas 8 PG'), findsOneWidget);
    expect(enabledClassPanels(tester, 'fighter-second-wind'), isFalse);

    await tapClassPanels(tester, 'fighter-action-surge');
    expect(repo.resourceSpends.last, (id: 'f2', amount: 1));
  });
  testWidgets('monk: ki points, Flurry of Blows spends 1 and martial arts die', (tester) async {
    final repo = repoClassPanels('monk', 5, resources: [resourceClassPanels('k1', 'ki', 'Ki', 5)]);
    await pumpClassPanels(tester, characters: repo);
    expect(find.text('Dado de artes marciales: d6'), findsOneWidget);
    expect(textClassPanels(tester, 'monk-ki-dc'), 'CD 11');

    await tapClassPanels(tester, 'monk-flurry-of-blows');
    expect(repo.resourceSpends, [(id: 'k1', amount: 1)]);
    expect(textClassPanels(tester, 'monk-ki-uses'), '4 / 5');
    expect(find.byKey(const Key('monk-martial-arts-critical')), findsOneWidget);
    await tapClassPanels(tester, 'monk-patient-defense');
    await tapClassPanels(tester, 'monk-step-of-the-wind');
    expect(repo.resourceSpends, hasLength(3));
  });
  testWidgets('cleric: Divine Intervention rolls 1d100 and answers by level', (tester) async {
    final repo = repoClassPanels('cleric', 10);
    await pumpClassPanels(tester, characters: repo, face: 7);
    await tapClassPanels(tester, 'cleric-divine-intervention-roll');
    expect(find.text('Intervención divina'), findsWidgets);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();
    expect(
      find.text('7: tu deidad interviene. No podrás pedirlo de nuevo en 7 días.'),
      findsOneWidget,
    );
  });
  testWidgets('rogue: Sneak Attack by level rolls and there are reminders', (tester) async {
    final repo = repoClassPanels('rogue', 5);
    await pumpClassPanels(tester, characters: repo, face: 4);
    expect(textClassPanels(tester, 'rogue-sneak-attack'), '3d6');
    expect(find.byKey(const Key('rogue-cunning-action')), findsOneWidget);
    expect(find.byKey(const Key('rogue-uncanny-dodge')), findsOneWidget);
    expect(find.byKey(const Key('rogue-evasion')), findsNothing);

    await tapClassPanels(tester, 'rogue-sneak-attack-roll');
    expect(find.byKey(const Key('dice-result')), findsOneWidget);
    expect(find.text('Ataque furtivo'), findsWidgets);
    expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '12');
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    await tapClassPanels(tester, 'rogue-sneak-attack-critical');
    expect(find.text('Tirar 6d6'), findsOneWidget);
    await tapClassPanels(tester, 'rogue-sneak-attack-roll');
    expect(tester.widget<Text>(find.byKey(const Key('dice-result-total'))).data, '24');
    expect(find.text('Ataque furtivo (crítico)'), findsOneWidget);
  });
  testWidgets('level 2 sorcerer: "Flexible Casting" opens the Font of Magic feature', (
    tester,
  ) async {
    final repo = repoClassPanels(
      'sorcerer',
      2,
      resources: [resourceClassPanels('s1', 'sorcery-points', 'Sorcery Points', 2)],
      spellSlots: [
        {'level': 1, 'max': 3, 'used': 0},
      ],
    );
    final catalog = FakeCatalogRepository(
      featureDetails: const {
        'font-of-magic': Feature(
          index: 'font-of-magic',
          name: 'Font of Magic',
          classIndex: 'sorcerer',
          level: 2,
          description: ['At 2nd level, you tap into a deep wellspring of magic within yourself.'],
        ),
      },
    );
    await pumpClassPanels(tester, characters: repo, catalog: catalog);

    final info = find.byKey(const Key('feature-info-font-of-magic'));
    expect(info, findsOneWidget);
    await tapClassPanels(tester, 'feature-info-font-of-magic');
    expect(find.byType(FeatureDetailPage), findsOneWidget);
    expect(find.byKey(const Key('feature-detail-name')), findsOneWidget);
    expect(find.text('Font of Magic'), findsWidgets);
    expect(find.text('Class: Hechicero', findRichText: true), findsOneWidget);
    expect(find.textContaining('deep wellspring of magic'), findsOneWidget);
  });
}
