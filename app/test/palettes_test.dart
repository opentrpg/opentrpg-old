import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_dnd5e/ui/action_type.dart';

import 'helpers/palette_helpers.dart';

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
    expect(AppPalette.ember.label, 'Nebula');
    expect(AppPalette.graphite.label, 'Onyx');
    for (final palette in AppPalette.values) {
      expect(palette.label, isNotEmpty);
      expect(palette.tokens(Brightness.dark), same(palette.dark));
      expect(palette.tokens(Brightness.light), same(palette.light));
    }
  });

  group('contraste WCAG AA', () {
    for (final palette in AppPalette.values) {
      for (final brightness in paletteVariants) {
        test(paletteName(palette, brightness), () {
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
          final textButton = theme.textButtonTheme.style!.foregroundColor!.resolve({})!;
          expect(contrastRatio(textButton, t.obsidian), greaterThanOrEqualTo(4.5));
          expect(
            contrastRatio(theme.snackBarTheme.actionTextColor!, t.bone),
            greaterThanOrEqualTo(4.5),
          );
          if (palette != AppPalette.ember) {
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
              reason: '${kind.name} sobre su chip',
            );
          }
        });
      }
    }
  });
}
