import 'package:flutter/material.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/combat_tabs.dart';

import 'combat_fixtures.dart';

void main() {
  group('Status tab and the campaign optional rules', () {
    IconButton button(WidgetTester tester, String key) =>
        tester.widget<IconButton>(find.byKey(Key(key)));

    testWidgets('a base campaign shows inspiration as yes/no and no desperation', (tester) async {
      final repo = repoCombat();
      await pumpCombat(tester, characters: repo, role: CampaignRole.dm);
      await openCombatSection(tester, 'status');

      final pip = tester.widget<Icon>(find.byKey(const Key('inspiration-value')));
      expect(pip.icon, Icons.circle);
      expect(button(tester, 'inspiration-plus').onPressed, isNull);
      expect(find.byKey(const Key('combat-desperation')), findsNothing);
      expect(find.byKey(const Key('desperation-value')), findsNothing);

      await tapCombat(tester, 'inspiration-minus');
      expect(repo.combatPatches.last.inspirationPoints, 0);
      expect(
        tester.widget<Icon>(find.byKey(const Key('inspiration-value'))).icon,
        Icons.circle_outlined,
      );
      expect(button(tester, 'inspiration-plus').onPressed, isNotNull);
    });

    testWidgets('inspiration is capped at the campaign maximum', (tester) async {
      final repo = repoCombat(inspirationMax: 2);
      await pumpCombat(tester, characters: repo, role: CampaignRole.dm);
      await openCombatSection(tester, 'status');
      String value() => tester.widget<Text>(find.byKey(const Key('inspiration-value'))).data!;
      expect(value(), '1');

      await tapCombat(tester, 'inspiration-plus');
      expect(repo.combatPatches.last.inspirationPoints, 2);
      expect(value(), '2');
      expect(button(tester, 'inspiration-plus').onPressed, isNull);
    });

    testWidgets('desperation shows with its maximum when the rule is on', (tester) async {
      final repo = repoCombat(desperationPoints: 1, desperationMax: 2);
      await pumpCombat(tester, characters: repo, role: CampaignRole.dm);
      await openCombatSection(tester, 'status');
      String value() => tester.widget<Text>(find.byKey(const Key('desperation-value'))).data!;
      expect(find.byKey(const Key('combat-desperation')), findsOneWidget);
      expect(value(), '1');

      await tapCombat(tester, 'desperation-plus');
      expect(repo.combatPatches.last.desperationPoints, 2);
      expect(value(), '2');
      expect(button(tester, 'desperation-plus').onPressed, isNull);
      expect(button(tester, 'desperation-minus').onPressed, isNotNull);
    });
  });
}
