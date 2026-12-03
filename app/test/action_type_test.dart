import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/contrast.dart';
import 'package:opentrpg_core/core/theme/palettes.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_dnd5e/ui/action_type.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

void main() {
  group('ActionKind.fromCastingTime', () {
    test('action, bonus action and reaction', () {
      expect(ActionKind.fromCastingTime('1 action'), const ActionTiming(ActionKind.action));
      expect(
        ActionKind.fromCastingTime('1 bonus action'),
        const ActionTiming(ActionKind.bonusAction),
      );
      expect(ActionKind.fromCastingTime('1 action').label, 'Action');
      expect(ActionKind.fromCastingTime('1 bonus action').label, 'Bonus action');
      expect(ActionKind.fromCastingTime('1 reaction').label, 'Reaction');
      expect(ActionKind.fromCastingTime('1 reaction').note, isNull);
    });

    test('the reaction keeps its condition', () {
      final timing = ActionKind.fromCastingTime(
        '1 reaction, which you take when you are hit by an attack or targeted by the '
        'magic missile spell',
      );
      expect(timing.kind, ActionKind.reaction);
      expect(timing.label, 'Reaction');
      expect(
        timing.note,
        'which you take when you are hit by an attack or targeted by the magic missile spell',
      );
    });

    test('the long SRD times are translated', () {
      for (final (time, label) in [
        ('1 minute', '1 minute'),
        ('10 minutes', '10 minutes'),
        ('1 hour', '1 hour'),
        ('8 hours', '8 hours'),
        ('24 hours', '24 hours'),
      ]) {
        final timing = ActionKind.fromCastingTime(time);
        expect(timing.kind, ActionKind.other, reason: time);
        expect(timing.label, label, reason: time);
      }
    });

    test('an unknown time is shown as is', () {
      expect(ActionKind.fromCastingTime('1 round').label, '1 round');
      expect(ActionKind.fromCastingTime(null).kind, ActionKind.other);
    });
  });

  test('the four types have different colours in the default palette', () {
    for (final tokens in [AppTokens.dark, AppTokens.light]) {
      final colors = {for (final kind in ActionKind.values) kind.color(tokens)};
      expect(colors, hasLength(4));
      final texts = {for (final kind in ActionKind.values) kind.textColor(tokens)};
      expect(texts, hasLength(4));
    }
    expect(ActionKind.action.color(AppTokens.dark), AppTokens.dark.ember);
    expect(ActionKind.bonusAction.color(AppTokens.dark), isNot(AppTokens.dark.oldGold));
    expect(ActionKind.reaction.color(AppTokens.dark), AppTokens.dark.arcane);
    expect(ActionKind.other.color(AppTokens.dark), AppTokens.dark.boneMuted);
  });

  test('the bonus action is not gold: its tone stays away from every accent and reads', () {
    double distance(double a, double b) {
      final d = (a - b).abs() % 360;
      return d > 180 ? 360 - d : d;
    }

    for (final palette in AppPalette.values) {
      for (final brightness in Brightness.values) {
        final t = palette.tokens(brightness);
        final reason = '${palette.name} ${brightness.name}';
        final hue = HSLColor.fromColor(ActionKind.bonusAction.color(t)).hue;
        for (final accent in [t.ember, t.arcane, t.moss, t.blood, t.oldGold]) {
          expect(
            distance(hue, HSLColor.fromColor(accent).hue),
            greaterThanOrEqualTo(40),
            reason: reason,
          );
        }
        final text = ActionKind.bonusAction.textColor(t);
        final tint = ActionKind.bonusAction
            .color(t)
            .withValues(alpha: ActionTypeChip.backgroundAlpha);
        for (final surface in [t.obsidian, t.stone, t.stoneRaised]) {
          expect(
            contrastRatio(text, Color.alphaBlend(tint, surface)),
            greaterThanOrEqualTo(4.5),
            reason: reason,
          );
        }
      }
    }
  });

  testWidgets('the chip shows the icon and the label with its key', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              ActionTypeChip.castingTime('1 bonus action'),
              ActionTypeChip.castingTime('10 minutes', compact: true),
            ],
          ),
        ),
      ),
    );
    expect(find.byKey(const Key('action-kind-bonusAction')), findsOneWidget);
    expect(find.text('Bonus action'), findsOneWidget);
    expect(find.byKey(const Key('action-kind-other')), findsOneWidget);
    expect(find.text('10 minutes'), findsOneWidget);
    AppIcons iconIn(String key) => tester
        .widget<AppIcon>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(AppIcon)))
        .icon;
    expect(iconIn('action-kind-bonusAction'), AppIcons.actionBonus);
    expect(iconIn('action-kind-other'), AppIcons.actionTime);
  });

  test('each action kind has its own action icon', () {
    expect(ActionKind.values.map((k) => k.icon), [
      AppIcons.actionMain,
      AppIcons.actionBonus,
      AppIcons.actionReaction,
      AppIcons.actionFree,
    ]);
    expect(ActionKind.fromCastingTime('1 hour').icon, AppIcons.actionTime);
    expect(ActionKind.fromCastingTime('Special').icon, AppIcons.actionFree);
  });
}
