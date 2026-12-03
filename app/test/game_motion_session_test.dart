import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/flames.dart';
import 'package:opentrpg_core/core/motion/flash.dart';
import 'package:opentrpg_core/core/motion/pulse.dart';
import 'package:opentrpg_core/core/motion/shake.dart';
import 'package:opentrpg_core/core/motion/vignette.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_support.dart';

import 'helpers/character_fakes.dart';

import 'game_motion_fixtures.dart';

void main() {
  group('My session · combat', () {
    testWidgets('damage shakes the hit point card and healing makes it pulse', (tester) async {
      await motionPumpPlayer(tester);
      final shake = find.byKey(const Key('hp-shake'));
      final pulse = find.byKey(const Key('hp-pulse'));
      expect(find.byType(ShakeAndTint), findsOneWidget);
      expect(tester.widget<ShakeAndTint>(shake).trigger, isNull);
      expect(tester.widget<PulseTint>(pulse).trigger, isNull);

      await motionDamage(tester, 5);
      expect(tester.widget<ShakeAndTint>(shake).trigger, 1);
      expect(tester.widget<PulseTint>(pulse).trigger, isNull);

      await motionDamage(tester, 1, button: 'hp-plus');
      expect(tester.widget<PulseTint>(pulse).trigger, 1);
      expect(tester.widget<ShakeAndTint>(shake).trigger, 1);
    });

    testWidgets('only temporary hit points do not shake the card', (tester) async {
      await motionPumpPlayer(tester);
      await motionDamage(tester, 2);
      expect(tester.widget<ShakeAndTint>(find.byKey(const Key('hp-shake'))).trigger, isNull);
    });

    testWidgets('at 0 HP the dark vignette covers the session and the saves are pips', (
      tester,
    ) async {
      await motionPumpPlayer(tester);
      final vignette = find.byKey(const Key('player-vignette'));
      expect(tester.widget<DarkVignette>(vignette).active, isFalse);
      expect(find.byKey(const Key('death-saves')), findsNothing);

      await motionDamage(tester, 30);

      expect(tester.widget<DarkVignette>(vignette).active, isTrue);
      final saves = find.byKey(const Key('death-saves'));
      expect(saves, findsOneWidget);
      expect(find.descendant(of: saves, matching: find.byType(Pip)), findsNWidgets(6));

      await motionTapKey(tester, 'death-success-0');
      final lit = tester
          .widgetList<Pip>(find.descendant(of: saves, matching: find.byType(Pip)))
          .where((p) => p.filled);
      expect(lit, hasLength(1));

      await motionDamage(tester, 5, button: 'hp-plus');
      expect(tester.widget<DarkVignette>(vignette).active, isFalse);
    });

    testWidgets('Rage and Reckless Attack light their flames', (tester) async {
      await motionPumpPlayer(
        tester,
        character: makeCharacterJson(
          status: 'Active',
          classes: const [
            {'classIndex': 'barbarian', 'className': 'Barbarian', 'level': 3},
          ],
          combat: makeCombatJson(
            classPanels: [
              {
                'classIndex': 'barbarian',
                'level': 3,
                'data': {
                  'rageDamageBonus': 2,
                  'rageUses': {'max': 3, 'used': 0},
                  'recklessAttack': true,
                },
              },
            ],
          ),
        ),
      );
      final rage = find.byKey(const Key('rage-flames'));
      final reckless = find.byKey(const Key('reckless-flames'));
      expect(tester.widget<FlameBorder>(rage).active, isFalse);
      expect(tester.widget<FlameBorder>(reckless).active, isFalse);

      await motionTapKey(tester, 'rage-start');
      expect(tester.widget<FlameBorder>(rage).active, isTrue);
      expect(find.descendant(of: rage, matching: find.byKey(const Key('rage-active'))), findsOne);

      await motionTapKey(tester, 'reckless-toggle');
      expect(tester.widget<FlameBorder>(reckless).active, isTrue);

      await motionTapKey(tester, 'rage-next-round');
      expect(tester.widget<FlameBorder>(reckless).active, isFalse);
      expect(tester.widget<FlameBorder>(rage).active, isTrue);

      await motionTapKey(tester, 'rage-end');
      expect(tester.widget<FlameBorder>(rage).active, isFalse);
    });

    testWidgets('Divine Smite fires the golden flash', (tester) async {
      final (fakes: _, :characters, hub: _) = await motionPumpPlayer(
        tester,
        character: makeCharacterJson(
          status: 'Active',
          classes: const [
            {'classIndex': 'paladin', 'className': 'Paladin', 'level': 5},
          ],
          combat: makeCombatJson(
            classPanels: [
              {
                'classIndex': 'paladin',
                'level': 5,
                'data': {
                  'layOnHands': {'pool': 25, 'used': 0},
                  'divineSmite': {
                    'slotsByLevel': [
                      {'level': 1, 'available': 2, 'extraDice': 2},
                    ],
                  },
                  'channelDivinity': {'max': 1, 'used': 0},
                },
              },
            ],
          ),
        ),
      );
      final flash = find.byKey(const Key('smite-flash'));
      expect(tester.widget<RadialFlash>(flash).trigger, isNull);

      await motionTapKey(tester, 'smite-confirm');
      expect(characters.smites, [1]);
      expect(tester.widget<RadialFlash>(flash).trigger, 1);
    });

    testWidgets('the level up card beats with its glyph', (tester) async {
      await motionPumpPlayer(
        tester,
        character: makeCharacterJson(
          status: 'Active',
          combat: makeCombatJson(),
          pendingLevelUpTo: 4,
        ),
      );
      final seal = find.byKey(const Key('level-up-seal'), skipOffstage: false);
      expect(
        find.descendant(
          of: find.byKey(const Key('level-up-card'), skipOffstage: false),
          matching: seal,
          skipOffstage: false,
        ),
        findsOneWidget,
      );
      final icon = find.descendant(
        of: seal,
        matching: find.byType(AppIcon, skipOffstage: false),
        skipOffstage: false,
      );
      expect(tester.widget<AppIcon>(icon).icon, AppIcons.levelUp);
      expect(tester.widget<PulseSeal>(seal).active, isTrue);
    });
  });
}
