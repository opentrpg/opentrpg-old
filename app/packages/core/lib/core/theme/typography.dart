import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

export 'font_labels.dart';

enum TitleFont {
  almendra(family: 'Almendra'),

  cinzel(family: 'Cinzel'),

  imFellEnglish(family: 'IMFellEnglish', hasBold: false),

  sameAsBody();

  const TitleFont({this.family, this.hasBold = true});

  final String? family;

  final bool hasBold;
}

enum BodyFont {
  sourceSans3(family: 'SourceSans3'),

  atkinsonHyperlegibleNext(family: 'AtkinsonHyperlegibleNext'),

  lora(family: 'Lora'),

  system();

  const BodyFont({this.family});

  final String? family;
}

@immutable
class AppFontSet {
  const AppFontSet({this.title = TitleFont.cinzel, this.body = BodyFont.atkinsonHyperlegibleNext});

  static const standard = AppFontSet();

  final TitleFont title;
  final BodyFont body;

  String get bodyFamily => body.family ?? _systemFamily;

  String get titleFamily => title.family ?? bodyFamily;

  FontWeight get titleBold => title.hasBold ? FontWeight.w700 : FontWeight.w400;

  static String get _systemFamily =>
      Typography.material2021(platform: defaultTargetPlatform).black.bodyMedium?.fontFamily ??
      'Roboto';

  @override
  bool operator ==(Object other) =>
      other is AppFontSet && other.title == title && other.body == body;

  @override
  int get hashCode => Object.hash(title, body);
}

abstract final class AppFonts {
  static const display = 'Cinzel';

  static const body = 'AtkinsonHyperlegibleNext';

  static AppFontSet active = AppFontSet.standard;
}

abstract final class AppTypography {
  static TextStyle sans({
    FontWeight weight = FontWeight.w400,
    Color? color,
    double? fontSize,
    AppFontSet? fonts,
  }) => TextStyle(
    fontFamily: (fonts ?? AppFonts.active).bodyFamily,
    fontWeight: weight,
    fontVariations: [FontVariation.weight(weight.value.toDouble())],
    color: color,
    fontSize: fontSize,
  );

  static TextStyle get numeric => numericOf(AppFonts.active);

  static TextStyle numericOf(AppFontSet fonts) => TextStyle(
    fontFamily: fonts.bodyFamily,
    fontWeight: FontWeight.w600,
    fontVariations: const [FontVariation.weight(600)],
    fontFeatures: const [FontFeature.tabularFigures()],
  );

  static TextStyle title({FontWeight weight = FontWeight.w700, Color? color, AppFontSet? fonts}) {
    final set = fonts ?? AppFonts.active;
    final w = weight.value > set.titleBold.value ? set.titleBold : weight;
    return TextStyle(
      fontFamily: set.titleFamily,
      fontWeight: w,
      fontVariations: [FontVariation.weight(w.value.toDouble())],
      color: color,
    );
  }

  static TextStyle name([TextStyle? base]) =>
      (base ?? const TextStyle()).merge(title(weight: base?.fontWeight ?? FontWeight.w700));

  static TextTheme textTheme(AppTokens t, [AppFontSet fonts = AppFontSet.standard]) {
    TextStyle heading(Color color, [FontWeight weight = FontWeight.w700]) =>
        title(weight: weight, color: color, fonts: fonts);
    TextStyle body(Color color, [FontWeight weight = FontWeight.w400]) =>
        sans(weight: weight, color: color, fonts: fonts);

    return TextTheme(
      displayLarge: heading(t.bone, FontWeight.w400),
      displayMedium: heading(t.bone, FontWeight.w400),
      displaySmall: heading(t.bone, FontWeight.w400),
      headlineLarge: body(t.bone, FontWeight.w700),
      headlineMedium: body(t.bone, FontWeight.w700),
      headlineSmall: body(t.bone, FontWeight.w700),
      titleLarge: body(t.bone, FontWeight.w700),
      titleMedium: body(t.bone, FontWeight.w700),
      titleSmall: body(t.bone, FontWeight.w700),
      bodyLarge: body(t.bone),
      bodyMedium: body(t.bone),
      bodySmall: body(t.boneMuted),
      labelLarge: body(t.bone, FontWeight.w600),
      labelMedium: body(t.bone, FontWeight.w600),
      labelSmall: body(t.bone, FontWeight.w600),
    );
  }
}
