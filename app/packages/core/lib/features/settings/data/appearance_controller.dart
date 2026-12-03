import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../core/theme/app_style.dart';
import '../../../core/theme/palettes.dart';
import '../../../core/theme/typography.dart';
import '../../../core/units/measure_units.dart';

enum TextSizePreference {
  normal(1),
  large(1.2),
  extraLarge(1.4);

  const TextSizePreference(this.scale);

  final double scale;
}

@immutable
class AppearanceSettings {
  const AppearanceSettings({
    this.themeMode = ThemeMode.system,
    this.textSize = TextSizePreference.normal,
    this.palette = AppPalette.ember,
    this.titleFont = TitleFont.cinzel,
    this.bodyFont = BodyFont.atkinsonHyperlegibleNext,
    this.styleKind = AppStyleKind.notebook,
    this.classColors = true,
    this.textures = true,
    this.units,
  });

  final ThemeMode themeMode;
  final TextSizePreference textSize;
  final AppPalette palette;
  final TitleFont titleFont;
  final BodyFont bodyFont;
  final AppStyleKind styleKind;

  final bool classColors;

  final bool textures;

  final MeasureUnits? units;

  MeasureUnits get effectiveUnits => units ?? defaultMeasureUnits();

  AppFontSet get fonts => AppFontSet(title: titleFont, body: bodyFont);

  AppStyle get style => AppStyle(kind: styleKind, classColors: classColors, textures: textures);

  AppearanceSettings copyWith({
    ThemeMode? themeMode,
    TextSizePreference? textSize,
    AppPalette? palette,
    TitleFont? titleFont,
    BodyFont? bodyFont,
    AppStyleKind? styleKind,
    bool? classColors,
    bool? textures,
    MeasureUnits? units,
  }) => AppearanceSettings(
    themeMode: themeMode ?? this.themeMode,
    textSize: textSize ?? this.textSize,
    palette: palette ?? this.palette,
    titleFont: titleFont ?? this.titleFont,
    bodyFont: bodyFont ?? this.bodyFont,
    styleKind: styleKind ?? this.styleKind,
    classColors: classColors ?? this.classColors,
    textures: textures ?? this.textures,
    units: units ?? this.units,
  );

  @override
  bool operator ==(Object other) =>
      other is AppearanceSettings &&
      other.themeMode == themeMode &&
      other.textSize == textSize &&
      other.palette == palette &&
      other.titleFont == titleFont &&
      other.bodyFont == bodyFont &&
      other.styleKind == styleKind &&
      other.classColors == classColors &&
      other.textures == textures &&
      other.units == units;

  @override
  int get hashCode => Object.hash(
    themeMode,
    textSize,
    palette,
    titleFont,
    bodyFont,
    styleKind,
    classColors,
    textures,
    units,
  );
}

const themeModeKey = 'appearance.theme';
const textSizeKey = 'appearance.textSize';
const paletteKey = 'appearance.palette';
const titleFontKey = 'appearance.titleFont';
const bodyFontKey = 'appearance.bodyFont';
const styleKindKey = 'appearance.style';
const classColorsKey = 'appearance.classColors';
const texturesKey = 'appearance.textures';
const unitsKey = 'appearance.units';

const appearanceKeys = [
  themeModeKey,
  textSizeKey,
  paletteKey,
  titleFontKey,
  bodyFontKey,
  styleKindKey,
  classColorsKey,
  texturesKey,
  unitsKey,
];

class AppearanceController extends Notifier<AppearanceSettings> {
  @override
  AppearanceSettings build() {
    final prefs = ref.read(localPreferencesProvider);
    T parse<T extends Enum>(List<T> values, String key, T fallback) {
      final stored = prefs?.getString(key);
      return values.where((value) => value.name == stored).firstOrNull ?? fallback;
    }

    bool flag(String key, bool fallback) {
      final stored = prefs?.get(key);
      return stored is bool ? stored : fallback;
    }

    const defaults = AppearanceSettings();
    return AppearanceSettings(
      themeMode: parse(ThemeMode.values, themeModeKey, defaults.themeMode),
      textSize: parse(TextSizePreference.values, textSizeKey, defaults.textSize),
      palette: parse(AppPalette.values, paletteKey, defaults.palette),
      titleFont: parse(TitleFont.values, titleFontKey, defaults.titleFont),
      bodyFont: parse(BodyFont.values, bodyFontKey, defaults.bodyFont),
      styleKind: parse(AppStyleKind.values, styleKindKey, defaults.styleKind),
      classColors: flag(classColorsKey, defaults.classColors),
      textures: flag(texturesKey, defaults.textures),
      units: MeasureUnits.values.where((u) => u.name == prefs?.getString(unitsKey)).firstOrNull,
    );
  }

  void _store(String key, Object value) {
    final prefs = ref.read(localPreferencesProvider);
    if (prefs == null) return;
    (value is bool ? prefs.setBool(key, value) : prefs.setString(key, '$value')).ignore();
  }

  void selectThemeMode(ThemeMode mode) {
    state = state.copyWith(themeMode: mode);
    _store(themeModeKey, mode.name);
  }

  void selectTextSize(TextSizePreference size) {
    state = state.copyWith(textSize: size);
    _store(textSizeKey, size.name);
  }

  void selectPalette(AppPalette palette) {
    state = state.copyWith(palette: palette);
    _store(paletteKey, palette.name);
  }

  void selectTitleFont(TitleFont font) {
    state = state.copyWith(titleFont: font);
    _store(titleFontKey, font.name);
  }

  void selectBodyFont(BodyFont font) {
    state = state.copyWith(bodyFont: font);
    _store(bodyFontKey, font.name);
  }

  void selectStyle(AppStyleKind kind) {
    state = state.copyWith(styleKind: kind);
    _store(styleKindKey, kind.name);
  }

  void setClassColors(bool enabled) {
    state = state.copyWith(classColors: enabled);
    _store(classColorsKey, enabled);
  }

  void setTextures(bool enabled) {
    state = state.copyWith(textures: enabled);
    _store(texturesKey, enabled);
  }

  void selectUnits(MeasureUnits units) {
    state = state.copyWith(units: units);
    _store(unitsKey, units.name);
  }

  void reset() {
    state = const AppearanceSettings();
    final prefs = ref.read(localPreferencesProvider);
    for (final key in appearanceKeys) {
      prefs?.remove(key).ignore();
    }
  }
}

final appearanceProvider = NotifierProvider<AppearanceController, AppearanceSettings>(
  AppearanceController.new,
);
