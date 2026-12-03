import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';

import 'class_panel_renderer_fixtures.dart';
import 'combat_fixtures.dart';
import 'combat_server_panels_fixtures.dart';

void main() {
  group('paladin from the server panel', () {
    testWidgets('Lay on Hands: the slider chooses the amount healed on yourself', (tester) async {
      final repo = panelsRepo(paladinOnlyClasses, [paladinFullJson()], ally: true);
      await pumpCombat(tester, characters: repo);
      expect(find.text('20 / 25 uses'), findsOneWidget);

      await tester.drag(find.byKey(const Key('lay-on-hands-slider')), const Offset(100, 0));
      await tester.pumpAndSettle();
      final amount = int.parse(
        tester.widget<Text>(find.byKey(const Key('lay-on-hands-amount'))).data!,
      );
      expect(amount, greaterThan(1));
      expect(find.text('Use on self'), findsOneWidget);
      expect(find.text('Use on another'), findsOneWidget);

      await tapCombat(tester, 'lay-on-hands-use-self');
      expect(repo.runs.single.classIndex, 'paladin');
      expect(repo.runs.single.row, 'lay-on-hands');
      expect(repo.runs.single.params, {'amount': amount, 'target': 'self'});
    });

    testWidgets('Lay on Hands: another character is chosen from the campaign', (tester) async {
      final repo = panelsRepo(paladinOnlyClasses, [paladinFullJson()], ally: true);
      await pumpCombat(tester, characters: repo);
      await tapCombat(tester, 'lay-on-hands-use-other');
      expect(find.byKey(const Key('loh-target-ch2')), findsOneWidget);
      expect(find.byKey(const Key('loh-target-ch1')), findsNothing);
      await tapCombat(tester, 'loh-target-ch2');
      expect(repo.runs.single.params, {'amount': 1, 'target': 'other', 'targetCharacterId': 'ch2'});
    });

    testWidgets('Lay on Hands: without a pool both buttons are disabled', (tester) async {
      final repo = panelsRepo(paladinOnlyClasses, [paladinFullJson(lohMax: 5, lohUsed: 5)]);
      await pumpCombat(tester, characters: repo);
      for (final key in ['lay-on-hands-use-self', 'lay-on-hands-use-other']) {
        expect(tester.widget<ButtonStyleButton>(find.byKey(Key(key))).onPressed, isNull);
      }
    });

    testWidgets('Channel Divinity shows its uses and the oath action spends it', (tester) async {
      final repo = panelsRepo(paladinOnlyClasses, [paladinFullJson()]);
      await pumpCombat(tester, characters: repo);
      expect(find.text('1 / 1 uses'), findsOneWidget);
      await tapCombat(tester, 'sacred-weapon-use');
      expect(repo.runs.single.row, 'sacred-weapon');
      expect(repo.runs.single.params, isEmpty);
      expect(find.byKey(const Key('sacred-weapon-active')), findsOneWidget);
      await tapCombat(tester, 'sacred-weapon-end');
      expect(repo.runs.last.params, {'end': true});
    });

    testWidgets('the aura and Divine Sense come as values of the notes', (tester) async {
      final repo = panelsRepo(paladinOnlyClasses, [paladinFullJson()]);
      await pumpCombat(tester, characters: repo);
      expect(find.byKey(const Key('aura-of-protection-value-range')), findsOneWidget);
      expect(find.text('Range: 10'), findsOneWidget);
      expect(find.byKey(const Key('divine-sense-value-uses')), findsOneWidget);
    });
  });
}
