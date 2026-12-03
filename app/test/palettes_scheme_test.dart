import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/palette_helpers.dart';

void main() {
  group('Onyx', () {
    for (final brightness in paletteVariants) {
      test(
        'the most sober: almost neutral surfaces (${paletteName(AppPalette.graphite, brightness)})',
        () {
          final t = AppPalette.graphite.tokens(brightness);
          for (final c in [t.obsidian, t.stone, t.stoneRaised]) {
            expect(HSLColor.fromColor(c).saturation, lessThan(0.25));
          }
        },
      );
    }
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
          expect(theme.colorScheme.outline, t.edge);
          expect(theme.colorScheme.outlineVariant, t.rune);
          expect(theme.scaffoldBackgroundColor, t.obsidian);
          expect(theme.cardTheme.color, Colors.transparent);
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

  group('tonal buttons', () {
    for (final palette in AppPalette.values) {
      for (final brightness in paletteVariants) {
        test(paletteName(palette, brightness), () {
          final t = palette.tokens(brightness);
          for (final (role, tone) in [
            ('damage', t.blood),
            ('heal', t.moss),
            ('primary', t.ember),
          ]) {
            final colors = tonalButtonColors(t, tone: tone);
            expect(colors.background, Color.alphaBlend(tone.withValues(alpha: 0.16), t.stone));
            expect(colors.border, tone, reason: role);
            expect(
              contrastRatio(colors.foreground, colors.background),
              greaterThanOrEqualTo(4.5),
              reason: role,
            );
            expect(
              hueDistance(HSLColor.fromColor(colors.foreground).hue, HSLColor.fromColor(tone).hue),
              lessThan(palette == AppPalette.graphite && role == 'primary' ? 360 : 8),
              reason: role,
            );
          }
        });
      }
    }
  });
}
