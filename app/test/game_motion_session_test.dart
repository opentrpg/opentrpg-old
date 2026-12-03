import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/motion/flash.dart';
import 'package:opentrpg_core/core/motion/shake.dart';
import 'package:opentrpg_core/core/motion/vignette.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/combat_support.dart';

import 'class_panel_renderer_fixtures.dart' show paladinFullJson;
import 'combat_server_panels_fixtures.dart';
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
      final marked = tester
          .widgetList<Pip>(find.descendant(of: saves, matching: find.byType(Pip)))
          .where((p) => !p.filled);
      expect(marked, hasLength(1));

      await motionDamage(tester, 5, button: 'hp-plus');
      expect(tester.widget<DarkVignette>(vignette).active, isFalse);
    });

    testWidgets('Divine Smite fires the golden flash', (tester) async {
      final (fakes: _, :characters, hub: _) = await motionPumpPlayer(
        tester,
        character: makeCharacterJson(
          status: 'Active',
          classes: paladinOnlyClasses,
          combat: {
            ...makeCombatJson(
              spellSlots: [
                {'level': 1, 'max': 2, 'used': 0},
              ],
            ),
            'panels': [paladinFullJson()],
          },
        ),
        repository: (json) => RunPanelsRepository(characters: [json]),
      );
      final flash = find.byKey(const Key('divine-smite-flash'));
      expect(tester.widget<RadialFlash>(flash).trigger, isNull);

      await motionTapKey(tester, 'divine-smite-use');
      await motionTapKey(tester, 'divine-smite-confirm');
      expect((characters as RunPanelsRepository).runs.single.params, {'slotLevel': 1});
      expect(tester.widget<RadialFlash>(flash).trigger, 1);
    });

    testWidgets('the granted level waits in To do with its glyph', (tester) async {
      await motionPumpPlayer(
        tester,
        character: makeCharacterJson(
          status: 'Active',
          combat: makeCombatJson(),
          pendingLevelUpTo: 4,
        ),
      );
      final icon = find.descendant(
        of: find.byKey(const Key('todo-level-up:ch1:4')),
        matching: find.byType(AppIcon),
      );
      expect(tester.widget<AppIcon>(icon).icon, AppIcons.levelUp);
    });
  });
}
