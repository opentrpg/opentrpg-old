import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/theme_helpers.dart';

void main() {
  group('tokens', () {
    test('exist in both brightnesses with the contract values', () {
      expect(AppTokens.of(Brightness.light), same(AppTokens.light));
      expect(AppTokens.of(Brightness.dark), same(AppTokens.dark));
      const dark = AppTokens.dark;
      expect(dark.obsidian, const Color(0xFF0F0A1C));
      expect(dark.stone, const Color(0xFF1A1330));
      expect(dark.stoneRaised, const Color(0xFF241B40));
      expect(dark.bone, const Color(0xFFF2ECFF));
      expect(dark.boneMuted, const Color(0xFFB6AAD6));
      expect(dark.ember, const Color(0xFFB77CFF));
      expect(dark.arcane, const Color(0xFF6CB8FF));
      expect(dark.moss, const Color(0xFF4ED39A));
      expect(dark.blood, const Color(0xFFFF5C86));
      expect(dark.oldGold, const Color(0xFFF3C55A));
      expect(dark.rune, const Color(0xFF3B2E63));
      expect(AppTokens.light.obsidian, const Color(0xFFF3EEFC));
      expect(AppTokens.light.bone, const Color(0xFF1A1030));
    });

    test('the accents keep their hue family between dark and light', () {
      for (final (name, d, l) in [
        ('ember', AppTokens.dark.ember, AppTokens.light.ember),
        ('arcane', AppTokens.dark.arcane, AppTokens.light.arcane),
        ('moss', AppTokens.dark.moss, AppTokens.light.moss),
        ('blood', AppTokens.dark.blood, AppTokens.light.blood),
        ('oldGold', AppTokens.dark.oldGold, AppTokens.light.oldGold),
      ]) {
        final dh = HSLColor.fromColor(d).hue;
        final lh = HSLColor.fromColor(l).hue;
        final diff = (dh - lh).abs() > 180 ? 360 - (dh - lh).abs() : (dh - lh).abs();
        expect(diff, lessThan(25), reason: name);
        expect(
          HSLColor.fromColor(l).lightness,
          lessThan(HSLColor.fromColor(d).lightness),
          reason: name,
        );
      }
    });

    test('the previous names are aliases of the new roles', () {
      for (final t in [AppTokens.light, AppTokens.dark]) {
        expect(t.parchment, t.obsidian);
        expect(t.parchmentDeep, t.stone);
        expect(t.ink, t.bone);
        expect(t.inkMuted, t.boneMuted);
        expect(t.gold, t.oldGold);
        expect(t.crimson, t.ember);
        expect(t.emerald, t.moss);
      }
    });

    test('are attached to both themes and map to the colour scheme', () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        final tokens = theme.extension<AppTokens>()!;
        expect(theme.colorScheme.primary, tokens.ember);
        expect(theme.colorScheme.secondary, tokens.oldGold);
        expect(theme.colorScheme.tertiary, tokens.arcane);
        expect(theme.colorScheme.surface, tokens.obsidian);
        expect(theme.colorScheme.onSurface, tokens.bone);
        expect(theme.colorScheme.outline, tokens.rune);
        expect(theme.scaffoldBackgroundColor, tokens.obsidian);
        expect(theme.useMaterial3, isTrue);
      }
    });

    test('lerp and copyWith', () {
      final mid = AppTokens.light.lerp(AppTokens.dark, 0.5);
      expect(mid.obsidian, Color.lerp(AppTokens.light.obsidian, AppTokens.dark.obsidian, 0.5));
      expect(AppTokens.light.copyWith(oldGold: Colors.red).oldGold, Colors.red);
      expect(AppTokens.light.copyWith(oldGold: Colors.red).gold, Colors.red);
      expect(AppTokens.light.copyWith(oldGold: Colors.red).bone, AppTokens.light.bone);
    });

    test('bone is readable (WCAG >= 4.5) on obsidian, stone and stoneRaised', () {
      for (final tokens in [AppTokens.light, AppTokens.dark]) {
        expect(themeContrast(tokens.bone, tokens.obsidian), greaterThanOrEqualTo(4.5));
        expect(themeContrast(tokens.bone, tokens.stone), greaterThanOrEqualTo(4.5));
        expect(themeContrast(tokens.bone, tokens.stoneRaised), greaterThanOrEqualTo(4.5));
      }
    });

    test('boneMuted is readable on obsidian, stone and stoneRaised', () {
      for (final tokens in [AppTokens.light, AppTokens.dark]) {
        expect(themeContrast(tokens.boneMuted, tokens.obsidian), greaterThanOrEqualTo(4.5));
        expect(themeContrast(tokens.boneMuted, tokens.stone), greaterThanOrEqualTo(4.5));
        expect(themeContrast(tokens.boneMuted, tokens.stoneRaised), greaterThanOrEqualTo(4.5));
      }
    });

    test('the main buttons are readable', () {
      for (final theme in [AppTheme.light(), AppTheme.dark()]) {
        final scheme = theme.colorScheme;
        expect(themeContrast(scheme.onPrimary, scheme.primary), greaterThanOrEqualTo(4.5));
        expect(themeContrast(scheme.error, scheme.surface), greaterThanOrEqualTo(4.5));
      }
    });
  });
}
