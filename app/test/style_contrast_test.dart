import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/palette_helpers.dart';

void main() {
  group('style contrast', () {
    for (final palette in AppPalette.values) {
      for (final brightness in paletteVariants) {
        test(paletteName(palette, brightness), () {
          final t = palette.tokens(brightness);
          final meanings = [
            ('blood', t.blood),
            ('moss', t.moss),
            ('arcane', t.arcane),
            ('oldGold', t.oldGold),
          ];
          for (final kind in AppStyleKind.values) {
            final style = AppStyle(kind: kind);
            final theme = AppTheme.build(
              brightness,
              palette: palette,
              style: style,
              activateFonts: false,
            );
            final button = theme.filledButtonTheme.style!;
            final fill = button.backgroundColor!.resolve({})!;
            final ink = button.foregroundColor!.resolve({})!;
            expect(contrastRatio(ink, fill), greaterThanOrEqualTo(6.5), reason: kind.name);

            final card = StyledCard.fillOf(t, style.tokens);
            final page = card.a == 0 ? t.obsidian : card;
            expect(contrastRatio(t.bone, page), greaterThanOrEqualTo(13.4), reason: kind.name);
            expect(contrastRatio(t.boneMuted, page), greaterThanOrEqualTo(6.4), reason: kind.name);

            for (final (role, color) in [...meanings, ('neutral', null)]) {
              final icon = rowIconColors(t, style.tokens, color);
              final behind = icon.fill ?? t.obsidian;
              expect(
                contrastRatio(icon.icon, behind),
                greaterThanOrEqualTo(4.5),
                reason: '${kind.name} $role icon',
              );
            }
            for (final (role, color) in meanings) {
              expect(contrastRatio(color, page), greaterThanOrEqualTo(3), reason: '$role marker');
            }
          }
          expect(contrastRatio(t.boneMuted, t.obsidian), greaterThanOrEqualTo(3));
          expect(contrastRatio(t.moss, t.rune), greaterThanOrEqualTo(3), reason: 'HP bar on its track');
        });
      }
    }
  });

  test('Notebook fills the main button with ink and Signage keeps the accent', () {
    for (final brightness in paletteVariants) {
      final t = AppPalette.ember.tokens(brightness);
      Color fill(AppStyleKind kind) => AppTheme.build(
        brightness,
        style: AppStyle(kind: kind),
        activateFonts: false,
      ).filledButtonTheme.style!.backgroundColor!.resolve({})!;
      expect(fill(AppStyleKind.notebook), t.bone);
      expect(fill(AppStyleKind.signage), t.ember);
    }
  });
}
