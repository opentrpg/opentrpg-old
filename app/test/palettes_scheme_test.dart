import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/palette_helpers.dart';

void main() {
  group('Ónix', () {
    for (final brightness in paletteVariants) {
      test(
        'la más sobria: superficies casi neutras (${paletteName(AppPalette.graphite, brightness)})',
        () {
          final t = AppPalette.graphite.tokens(brightness);
          for (final c in [t.obsidian, t.stone, t.stoneRaised]) {
            expect(HSLColor.fromColor(c).saturation, lessThan(0.25));
          }
        },
      );

      test('semánticos distinguibles (${paletteName(AppPalette.graphite, brightness)})', () {
        final t = AppPalette.graphite.tokens(brightness);
        final hues = {
          'moss': HSVColor.fromColor(t.moss),
          'blood': HSVColor.fromColor(t.blood),
          'arcane': HSVColor.fromColor(t.arcane),
        };
        final list = hues.values.toList();
        for (var i = 0; i < list.length; i++) {
          for (var j = i + 1; j < list.length; j++) {
            expect(hueDistance(list[i].hue, list[j].hue), greaterThan(60));
          }
        }
        expect(hueDistance(hues['moss']!.hue, 140), lessThan(30));
        expect(hueDistance(hues['blood']!.hue, 350), lessThan(25));
        expect(hueDistance(hues['arcane']!.hue, 245), lessThan(30));
      });
    }

    test('no recomienda los colores de clase', () {
      expect(AppPalette.graphite.recommendsClassColors, isFalse);
    });
  });

  group('sets de resina', () {
    test('cada set oscuro tiene su resina: un primario saturado y luminoso', () {
      for (final palette in AppPalette.values.where((p) => p != AppPalette.graphite)) {
        final ember = HSLColor.fromColor(palette.dark.ember);
        expect(ember.saturation, greaterThan(0.6), reason: palette.name);
        expect(relativeLuminance(palette.dark.ember), greaterThan(0.25), reason: palette.name);
      }
    });
  });

  group('esquema derivado', () {
    for (final palette in AppPalette.values) {
      for (final brightness in paletteVariants) {
        test(paletteName(palette, brightness), () {
          final t = palette.tokens(brightness);
          final theme = AppTheme.build(brightness, palette: palette);
          expect(theme.brightness, brightness);
          expect(theme.extension<AppTokens>(), same(t));
          expect(theme.colorScheme.brightness, brightness);
          expect(theme.colorScheme.primary, t.ember);
          expect(theme.colorScheme.secondary, t.oldGold);
          expect(theme.colorScheme.tertiary, t.arcane);
          expect(theme.colorScheme.surface, t.obsidian);
          expect(theme.colorScheme.onSurface, t.bone);
          expect(theme.colorScheme.onSurfaceVariant, t.boneMuted);
          expect(theme.colorScheme.surfaceContainerLow, t.stone);
          expect(theme.colorScheme.surfaceContainerHigh, t.stoneRaised);
          expect(theme.colorScheme.outline, t.rune);
          expect(theme.scaffoldBackgroundColor, t.obsidian);
          expect(theme.cardTheme.color, t.stone);
          final pageDarker = relativeLuminance(t.obsidian) < relativeLuminance(t.bone);
          expect(pageDarker, brightness == Brightness.dark);
          expect(
            contrastRatio(theme.colorScheme.onPrimaryContainer, theme.colorScheme.primaryContainer),
            greaterThanOrEqualTo(4.5),
          );
        });
      }
    }
  });

  group('botones tonales', () {
    for (final palette in AppPalette.values) {
      for (final brightness in paletteVariants) {
        test(paletteName(palette, brightness), () {
          final t = palette.tokens(brightness);
          for (final (role, tone) in [
            ('daño', t.blood),
            ('curar', t.moss),
            ('primario', t.ember),
          ]) {
            final colors = tonalButtonColors(t, brightness, tone: tone);
            expect(
              contrastRatio(colors.foreground, colors.background),
              greaterThanOrEqualTo(4.5),
              reason: role,
            );
          }
          if (brightness == Brightness.light) {
            for (final (role, tone) in [('daño', t.blood), ('curar', t.moss)]) {
              final fill = HSLColor.fromColor(
                tonalButtonColors(t, brightness, tone: tone).background,
              );
              expect(
                hueDistance(fill.hue, HSLColor.fromColor(tone).hue),
                lessThan(5),
                reason: role,
              );
              expect(fill.saturation, greaterThan(0.12), reason: role);
            }
          }
        });
      }
    }

    test('en claro el tono pesa más que en oscuro', () {
      expect(tonalAlphaLight, inInclusiveRange(0.36, 0.40));
      expect(tonalAlphaLight, greaterThan(tonalAlphaDark));
    });
  });
}
