import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/ui/action_type.dart';

const _variants = [Brightness.dark, Brightness.light];

String _name(AppPalette palette, Brightness brightness) =>
    '${palette.name} ${brightness == Brightness.dark ? 'oscura' : 'clara'}';

/// Smallest angle between two hues, in degrees.
double _hueDistance(double a, double b) {
  final d = (a - b).abs() % 360;
  return d > 180 ? 360 - d : d;
}

void main() {
  test('hay seis paletas con las claves del contrato y la actual por defecto', () {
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
    expect(AppPalette.ember.label, 'Nebulosa');
    expect(AppPalette.graphite.label, 'Ónix');
    for (final palette in AppPalette.values) {
      expect(palette.label, isNotEmpty);
      expect(palette.tokens(Brightness.dark), same(palette.dark));
      expect(palette.tokens(Brightness.light), same(palette.light));
    }
  });

  group('contraste WCAG AA', () {
    for (final palette in AppPalette.values) {
      for (final brightness in _variants) {
        test(_name(palette, brightness), () {
          final t = palette.tokens(brightness);
          final surfaces = {'obsidian': t.obsidian, 'stone': t.stone, 'stoneRaised': t.stoneRaised};
          for (final surface in surfaces.entries) {
            expect(
              contrastRatio(t.bone, surface.value),
              greaterThanOrEqualTo(4.5),
              reason: 'bone sobre ${surface.key}',
            );
            expect(
              contrastRatio(t.boneMuted, surface.value),
              greaterThanOrEqualTo(4.5),
              reason: 'boneMuted sobre ${surface.key}',
            );
            // Semantic text variants (healing, damage, magic, highlight).
            for (final (role, color) in [
              ('mossText', t.mossText),
              ('bloodText', t.bloodText),
              ('arcaneText', t.arcaneText),
              ('oldGoldText', t.oldGoldText),
            ]) {
              expect(
                contrastRatio(color, surface.value),
                greaterThanOrEqualTo(4.5),
                reason: '$role sobre ${surface.key}',
              );
            }
          }

          final theme = AppTheme.build(brightness, palette: palette);
          final scheme = theme.colorScheme;
          expect(
            contrastRatio(scheme.onPrimary, t.ember),
            greaterThanOrEqualTo(4.5),
            reason: 'texto de botón sobre ember',
          );
          expect(contrastRatio(scheme.error, scheme.surface), greaterThanOrEqualTo(4.5));
          expect(contrastRatio(scheme.onError, scheme.error), greaterThanOrEqualTo(4.5));
          // Text buttons on the page and the snack bar action on its inverted
          // background.
          final textButton = theme.textButtonTheme.style!.foregroundColor!.resolve({})!;
          expect(contrastRatio(textButton, t.obsidian), greaterThanOrEqualTo(4.5));
          expect(
            contrastRatio(theme.snackBarTheme.actionTextColor!, t.bone),
            greaterThanOrEqualTo(4.5),
          );
          if (palette != AppPalette.ember) {
            // New palettes: accents are usable as icons (3:1) on the page.
            for (final (role, color) in [
              ('ember', t.ember),
              ('moss', t.moss),
              ('blood', t.blood),
              ('arcane', t.arcane),
              ('oldGold', t.oldGold),
            ]) {
              expect(
                contrastRatio(color, t.obsidian),
                greaterThanOrEqualTo(3),
                reason: '$role sobre obsidian',
              );
            }
          }
        });
      }
    }
  });

  group('tipos de acción legibles sobre stone (fase 27)', () {
    for (final palette in AppPalette.values) {
      for (final brightness in _variants) {
        test(_name(palette, brightness), () {
          final t = palette.tokens(brightness);
          for (final kind in ActionKind.values) {
            final text = kind.textColor(t);
            expect(
              contrastRatio(text, t.stone),
              greaterThanOrEqualTo(4.5),
              reason: '${kind.name} sobre stone',
            );
            // On the chip's own tint over the card.
            final chip = Color.alphaBlend(
              kind.color(t).withValues(alpha: ActionTypeChip.backgroundAlpha),
              t.stone,
            );
            expect(
              contrastRatio(text, chip),
              greaterThanOrEqualTo(4.5),
              reason: '${kind.name} sobre su chip',
            );
          }
        });
      }
    }
  });

  group('Ónix', () {
    for (final brightness in _variants) {
      test(
        'la más sobria: superficies casi neutras (${_name(AppPalette.graphite, brightness)})',
        () {
          final t = AppPalette.graphite.tokens(brightness);
          for (final c in [t.obsidian, t.stone, t.stoneRaised]) {
            expect(HSLColor.fromColor(c).saturation, lessThan(0.25));
          }
        },
      );

      test('semánticos distinguibles (${_name(AppPalette.graphite, brightness)})', () {
        final t = AppPalette.graphite.tokens(brightness);
        final hues = {
          'moss': HSVColor.fromColor(t.moss),
          'blood': HSVColor.fromColor(t.blood),
          'arcane': HSVColor.fromColor(t.arcane),
        };
        final list = hues.values.toList();
        for (var i = 0; i < list.length; i++) {
          for (var j = i + 1; j < list.length; j++) {
            expect(_hueDistance(list[i].hue, list[j].hue), greaterThan(60));
          }
        }
        // Healing still reads green, damage red and magic blue-violet.
        expect(_hueDistance(hues['moss']!.hue, 140), lessThan(30));
        expect(_hueDistance(hues['blood']!.hue, 350), lessThan(25));
        expect(_hueDistance(hues['arcane']!.hue, 245), lessThan(30));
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
      for (final brightness in _variants) {
        test(_name(palette, brightness), () {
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
          // Dark variants are dark, light ones light.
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
      for (final brightness in _variants) {
        test(_name(palette, brightness), () {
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
            // Curar reads green and Daño red: the fill keeps the hue of its
            // tone, with colour enough not to look like a disabled grey.
            for (final (role, tone) in [('daño', t.blood), ('curar', t.moss)]) {
              final fill = HSLColor.fromColor(
                tonalButtonColors(t, brightness, tone: tone).background,
              );
              expect(
                _hueDistance(fill.hue, HSLColor.fromColor(tone).hue),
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
