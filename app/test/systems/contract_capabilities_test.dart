import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/core/systems/unsupported_system_ui.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';
import 'package:opentrpg_dnd5e/dice/d20_rolls.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import '../helpers/dice_helpers.dart';

DiceResult _d20(int face) => DiceExpression.parse('1d20+3').roll(SequenceRandom.always(face));

RollContext _context(String kind, int criticalRange) =>
    RollContext(kind: kind, system: {Dnd5eRollSystem.criticalRange: criticalRange});

void main() {
  group('the unsupported system', () {
    const system = UnsupportedSystemUi('stress');

    test('has no advantage, no money and no rests', () {
      expect(system.supportsAdvantage, isFalse);
      expect(system.quickDice, [4, 6, 8, 10, 12, 20, 100]);
      expect(system.diceSyntax.hasAdvantage, isFalse);
      expect(system.usesMoney, isFalse);
      expect(system.restOptions, isEmpty);
      expect(system.partyMeters('c1'), isNull);
      expect(system.shopPresets, isEmpty);
      expect(system.hasMagicItems, isFalse);
    });

    test('gives no outcome nor badge to a roll', () {
      expect(system.rollOutcome(_d20(20), const RollContext()), isNull);
      expect(system.rollOutcome(_d20(1), const RollContext(kind: plainRollKind)), isNull);
      expect(system.rollBadges(_d20(20), const RollContext()), isEmpty);
      expect(system.rollOutcomes, isEmpty);
    });
  });

  group('D&D 5e', () {
    const system = Dnd5eUi();

    test('a natural 20 is critical and a natural 1 a fumble', () {
      expect(system.rollOutcome(_d20(20), const RollContext())?.key, 'critical');
      expect(system.rollOutcome(_d20(20), const RollContext())?.tone, RollTone.success);
      expect(system.rollOutcome(_d20(1), const RollContext())?.key, 'fumble');
      expect(system.rollOutcome(_d20(1), const RollContext())?.tone, RollTone.failure);
      expect(system.rollOutcome(_d20(10), const RollContext()), isNull);
    });

    test('only attacks and death saves highlight the natural roll', () {
      expect(system.rollOutcome(_d20(20), const RollContext(kind: Dnd5eRollKind.check)), isNull);
      expect(system.rollOutcome(_d20(19), _context(Dnd5eRollKind.attack, 19))?.key, 'critical');
      expect(system.rollOutcome(_d20(19), _context(Dnd5eRollKind.deathSave, 19)), isNull);
      expect(system.rollOutcome(_d20(19), const RollContext(kind: Dnd5eRollKind.attack)), isNull);
      expect(
        system
            .rollBadges(_d20(20), const RollContext(kind: Dnd5eRollKind.attack))
            .map((b) => b.key),
        ['dice-natural', 'dice-critical'],
      );
      expect(
        system
            .rollBadges(_d20(1), const RollContext(kind: Dnd5eRollKind.deathSave))
            .map((b) => b.key),
        ['dice-natural', 'dice-death-save-double-failure'],
      );
    });

    test('renders a stored badge from its data in the current language', () {
      expect(
        system.rollBadgeLabel((key: 'dice-natural', values: {'natural': 7})),
        'Natural d20: 7',
      );
      expect(system.rollBadgeLabel((key: 'unknown', values: const {})), isEmpty);
      expect(system.name, 'Dungeons & Dragons 5e');
    });

    test('supports advantage on the d20', () {
      expect(system.supportsAdvantage, isTrue);
      expect(system.quickDice, [4, 6, 8, 10, 12, 20, 100]);
      expect(DiceExpression.parse('adv+2', system.diceSyntax).toString(), 'adv+2');
      expect(() => DiceExpression.parse('2d6adv', system.diceSyntax), throwsFormatException);
    });

    test('offers the short and the long rest and uses money', () {
      expect(system.restOptions.map((o) => o.key), ['short', 'long']);
      expect(system.describeRest(const PendingRest(id: 'r', kind: 'long')), 'long rest');
      expect(
        system.describeRest(
          const PendingRest(
            id: 'r',
            kind: 'short',
            payload: {
              'hitDice': {'fighter': 2},
            },
          ),
        ),
        'short rest (2 dice)',
      );
      expect(system.usesMoney, isTrue);
      expect(system.formatMeterChange(30, 21, 40), '30 → 21 / 40 HP (−9)');
    });
  });
}
