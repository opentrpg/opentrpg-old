import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageTransitionsBuilder;
import 'package:material_ui/material_ui.dart';

import '../motion/page_transitions.dart';
import 'app_style.dart';
import 'components.dart';
import 'components_navigation.dart';
import 'contrast.dart';
import 'palettes.dart';
import 'tokens.dart';
import 'typography.dart';

export 'app_icon.dart';
export 'app_style.dart';
export 'brand.dart';
export 'components.dart'
    show
        controlTextStyle,
        RuneDivider,
        SectionHeader,
        StoneCard,
        tonalAlpha,
        tonalButtonColors,
        tonalButtonStyle;
export 'contrast.dart';
export 'icon_label.dart';
export 'icons.dart';
export 'palettes.dart';
export 'resin.dart';
export 'row_icon.dart';
export 'stripe.dart';
export 'style_widgets.dart';
export 'textures.dart' show GrainBackground, GrainPainter, RuneCard;
export 'tokens.dart';
export 'typography.dart'
    show AppFontSet, AppFonts, AppTypography, BodyFont, BodyFontLabel, TitleFont, TitleFontLabel;

abstract final class AppTheme {
  static ThemeData light({
    AppPalette palette = AppPalette.ember,
    AppFontSet fonts = AppFontSet.standard,
    AppStyle style = AppStyle.standard,
  }) => build(Brightness.light, palette: palette, fonts: fonts, style: style);

  static ThemeData dark({
    AppPalette palette = AppPalette.ember,
    AppFontSet fonts = AppFontSet.standard,
    AppStyle style = AppStyle.standard,
  }) => build(Brightness.dark, palette: palette, fonts: fonts, style: style);

  static ColorScheme scheme(AppPalette palette, Brightness brightness) =>
      _derivedScheme(palette.tokens(brightness), brightness, palette.tokens(_flip(brightness)));

  static Brightness _flip(Brightness b) =>
      b == Brightness.dark ? Brightness.light : Brightness.dark;

  static ColorScheme _derivedScheme(AppTokens t, Brightness brightness, AppTokens other) {
    final dark = brightness == Brightness.dark;
    Color on(Color background) =>
        bestOn(background, [t.bone, t.obsidian, const Color(0xFFFFFFFF), const Color(0xFF000000)]);
    Color container(Color accent) =>
        Color.alphaBlend(accent.withValues(alpha: tonalAlpha), t.stone);
    final error = readableOn(t.blood, [t.obsidian], toward: t.bone);
    final primaryContainer = container(t.ember);
    final secondaryContainer = container(t.oldGold);
    final tertiaryContainer = container(t.arcane);
    final errorContainer = container(t.blood);
    return ColorScheme(
      brightness: brightness,
      primary: t.ember,
      onPrimary: on(t.ember),
      primaryContainer: primaryContainer,
      onPrimaryContainer: on(primaryContainer),
      secondary: t.oldGold,
      onSecondary: on(t.oldGold),
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: on(secondaryContainer),
      tertiary: t.arcane,
      onTertiary: on(t.arcane),
      tertiaryContainer: tertiaryContainer,
      onTertiaryContainer: on(tertiaryContainer),
      error: error,
      onError: on(error),
      errorContainer: errorContainer,
      onErrorContainer: on(errorContainer),
      surface: t.obsidian,
      onSurface: t.bone,
      onSurfaceVariant: t.boneMuted,
      surfaceContainerLowest: Color.lerp(t.obsidian, dark ? Colors.black : Colors.white, 0.35)!,
      surfaceContainerLow: t.stone,
      surfaceContainer: Color.lerp(t.stone, t.stoneRaised, 0.5)!,
      surfaceContainerHigh: t.stoneRaised,
      surfaceContainerHighest: Color.lerp(t.stoneRaised, t.bone, 0.08)!,
      outline: t.edge,
      outlineVariant: t.rune,
      shadow: const Color(0xFF000000),
      scrim: const Color(0xFF000000),
      inverseSurface: t.bone,
      onInverseSurface: t.obsidian,
      inversePrimary: other.ember,
      surfaceTint: Colors.transparent,
    );
  }

  static ThemeData build(
    Brightness brightness, {
    AppPalette palette = AppPalette.ember,
    AppFontSet fonts = AppFontSet.standard,
    AppStyle style = AppStyle.standard,
    bool activateFonts = true,
  }) {
    if (activateFonts) AppFonts.active = fonts;
    final tokens = palette.tokens(brightness);
    final scheme = AppTheme.scheme(palette, brightness);
    final text = AppTypography.textTheme(tokens, fonts);
    final components = AppComponentThemes(tokens, scheme, text, fonts, style.tokens);
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: tokens.obsidian,
      canvasColor: tokens.obsidian,
      textTheme: text,
      extensions: [tokens, style],
      appBarTheme: components.appBar,
      cardTheme: components.card,
      filledButtonTheme: components.filledButton,
      outlinedButtonTheme: components.outlinedButton,
      textButtonTheme: components.textButton,
      floatingActionButtonTheme: components.floatingActionButton,
      tabBarTheme: components.tabBar,
      chipTheme: components.chip,
      navigationBarTheme: components.navigationBar,
      navigationRailTheme: components.navigationRail,
      progressIndicatorTheme: components.progress,
      dividerTheme: components.divider,
      badgeTheme: components.badge,
      snackBarTheme: components.snackBar,
      dialogTheme: components.dialog,
      segmentedButtonTheme: components.segmentedButton,
      bottomSheetTheme: components.bottomSheet,
      popupMenuTheme: components.popupMenu,
      inputDecorationTheme: components.input,
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.linux: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.windows: FadeSlidePageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeSlidePageTransitionsBuilder(),
        },
      ),
    );
  }
}
