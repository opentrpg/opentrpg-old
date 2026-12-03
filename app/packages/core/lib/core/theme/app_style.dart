import 'package:material_ui/material_ui.dart';

enum RowIconFrame { none, outlined, filled }

@immutable
class AppStyle extends ThemeExtension<AppStyle> {
  const AppStyle({
    this.classColors = true,
    this.textures = true,
    this.rowIconFrame = RowIconFrame.outlined,
  });

  final bool classColors;

  final bool textures;

  final RowIconFrame rowIconFrame;

  static const standard = AppStyle();

  @override
  AppStyle copyWith({bool? classColors, bool? textures, RowIconFrame? rowIconFrame}) => AppStyle(
    classColors: classColors ?? this.classColors,
    textures: textures ?? this.textures,
    rowIconFrame: rowIconFrame ?? this.rowIconFrame,
  );

  @override
  AppStyle lerp(ThemeExtension<AppStyle>? other, double t) {
    if (other is! AppStyle) return this;
    return t < 0.5 ? this : other;
  }

  @override
  bool operator ==(Object other) =>
      other is AppStyle &&
      other.classColors == classColors &&
      other.textures == textures &&
      other.rowIconFrame == rowIconFrame;

  @override
  int get hashCode => Object.hash(classColors, textures, rowIconFrame);
}

extension AppStyleContext on BuildContext {
  AppStyle get appStyle => Theme.of(this).extension<AppStyle>() ?? AppStyle.standard;
}
