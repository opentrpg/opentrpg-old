import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'origin_choices_fixtures.dart';
import 'origin_choices_groups_fixtures.dart';
import 'origin_choices_instead_fixtures.dart';

void main() {
  group('grant groups in origin choices', () {
    test('a group carries its fixed part and its label', () {
      final accounting = OriginChoice.fromJson(accountingChoiceJson);
      expect(accounting.fixed.map((f) => f.name), ['Investigation']);
      expect((accounting.choose, accounting.label), (0, null));
      expect(OriginChoice.fromJson(tradeChoiceJson).label, 'Trato');
      expect(OriginChoice.fromJson(insteadChoiceJson).isInstead, isTrue);
      expect(OriginChoice.fromJson(tradeChoiceJson).isInstead, isFalse);
    });

    test('an option choice carries its fixed part and its label', () {
      final trade = LevelUpChoice.fromJson(guildTradeLevelUpChoiceJson);
      expect(trade.fixed.map((f) => f.index), ['nature']);
      expect(trade.label, 'Oficio del faro');
      expect(trade.replacementOnly, isFalse);
    });

    testWidgets('the origin step shows the fixed part read-only and one card per group', (
      tester,
    ) async {
      await originToBackground(
        tester,
        choices: [accountingChoiceJson, tradeChoiceJson, insteadChoiceJson],
      );
      await originNext(tester);
      expect(find.text('Granted: Investigation'), findsOneWidget);
      expect(find.byKey(const Key('origin-count-background.skills.contabilidad')), findsNothing);
      expect(find.text('Trato'), findsOneWidget);
      expect(
        find.byKey(const Key('origin-option-background.skills.trato-persuasion')),
        findsOneWidget,
      );
      expect(
        find.byKey(const Key('origin-choice-background.skills.contabilidad.instead')),
        findsOneWidget,
      );
    });
  });
}
