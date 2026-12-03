import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/ui/action_type.dart';

import 'helpers/palette_helpers.dart';

void main() {
  test('there are six palettes with the contract keys and the current one by default', () {
    expect(AppPalette.values.map((p) => p.name), [
      'ember',
      'graphite',
      'gold',
      'forest',
      'arcane',
      'blood',
    ]);
    expect(AppPalette.ember.dark, same(AppTokens.dark));
    expect(AppPalette.ember.light, same(AppTokens.light));
    expect(AppPalette.ember.label, 'Nebula');
    expect(AppPalette.graphite.label, 'Onyx');
    for (final palette in AppPalette.values) {
      expect(palette.label, isNotEmpty);
      expect(palette.tokens(Brightness.dark), same(palette.dark));
      expect(palette.tokens(Brightness.light), same(palette.light));
    }
  });

  group('measured contrast', () {
    for (final palette in AppPalette.values) {
      for (final brightness in paletteVariants) {
        test(paletteName(palette, brightness), () {
          final t = palette.tokens(brightness);
          expect(contrastRatio(t.bone, t.obsidian), greaterThanOrEqualTo(16));
          for (final (name, surface) in [
            ('obsidian', t.obsidian),
            ('stone', t.stone),
            ('stoneRaised', t.stoneRaised),
          ]) {
            expect(contrastRatio(t.bone, surface), greaterThanOrEqualTo(13.4), reason: name);
            expect(contrastRatio(t.boneMuted, surface), greaterThanOrEqualTo(6.4), reason: name);
            expect(contrastRatio(t.edge, surface), greaterThanOrEqualTo(3.35), reason: name);
          }
          for (final card in [t.stone, t.stoneRaised]) {
            for (final (role, color) in [
              ('blood', t.blood),
              ('moss', t.moss),
              ('arcane', t.arcane),
              ('oldGold', t.oldGold),
            ]) {
              expect(contrastRatio(color, card), greaterThanOrEqualTo(4.6), reason: role);
            }
          }

          final theme = AppTheme.build(brightness, palette: palette);
          final scheme = theme.colorScheme;
          expect(contrastRatio(scheme.onPrimary, t.ember), greaterThanOrEqualTo(6.5));
          expect(contrastRatio(scheme.error, scheme.surface), greaterThanOrEqualTo(4.5));
          expect(contrastRatio(scheme.onError, scheme.error), greaterThanOrEqualTo(4.5));
          final textButton = theme.textButtonTheme.style!.foregroundColor!.resolve({})!;
          expect(contrastRatio(textButton, t.obsidian), greaterThanOrEqualTo(4.5));
          final snack = theme.snackBarTheme;
          expect(snack.backgroundColor, t.stoneRaised);
          expect(contrastRatio(snack.actionTextColor!, t.stoneRaised), greaterThanOrEqualTo(4.5));
          expect(
            contrastRatio(snack.contentTextStyle!.color!, t.stoneRaised),
            greaterThanOrEqualTo(4.5),
          );
        });
      }
    }
  });

  group('fixed meanings', () {
    test('damage, healing, magic and pending are the same in every palette', () {
      for (final palette in AppPalette.values) {
        for (final (t, blood, moss, arcane, gold) in [
          (
            palette.dark,
            AppMeanings.bloodDark,
            AppMeanings.mossDark,
            AppMeanings.arcaneDark,
            AppMeanings.oldGoldDark,
          ),
          (
            palette.light,
            AppMeanings.bloodLight,
            AppMeanings.mossLight,
            AppMeanings.arcaneLight,
            AppMeanings.oldGoldLight,
          ),
        ]) {
          expect(
            [t.blood, t.moss, t.arcane, t.oldGold],
            [blood, moss, arcane, gold],
            reason: palette.name,
          );
        }
      }
    });

    test('the meaning hues stay apart', () {
      for (final colors in [
        [
          AppMeanings.bloodDark,
          AppMeanings.mossDark,
          AppMeanings.arcaneDark,
          AppMeanings.oldGoldDark,
        ],
        [
          AppMeanings.bloodLight,
          AppMeanings.mossLight,
          AppMeanings.arcaneLight,
          AppMeanings.oldGoldLight,
        ],
      ]) {
        final hues = colors.map((c) => HSVColor.fromColor(c).hue).toList();
        for (var i = 0; i < hues.length; i++) {
          for (var j = i + 1; j < hues.length; j++) {
            expect(hueDistance(hues[i], hues[j]), greaterThanOrEqualTo(35));
          }
        }
      }
    });
  });

  group('readable action types over stone', () {
    for (final palette in AppPalette.values) {
      for (final brightness in paletteVariants) {
        test(paletteName(palette, brightness), () {
          final t = palette.tokens(brightness);
          for (final kind in ActionKind.values) {
            final text = kind.textColor(t);
            expect(
              contrastRatio(text, t.stone),
              greaterThanOrEqualTo(4.5),
              reason: '${kind.name} sobre stone',
            );
            final chip = Color.alphaBlend(
              kind.color(t).withValues(alpha: ActionTypeChip.backgroundAlpha),
              t.stone,
            );
            expect(
              contrastRatio(text, chip),
              greaterThanOrEqualTo(4.5),
              reason: '${kind.name} over its chip',
            );
          }
        });
      }
    }
  });
}
