import 'package:material_ui/material_ui.dart';

@immutable
class AppStyle extends ThemeExtension<AppStyle> {
  const AppStyle({this.classColors = true, this.textures = true});

  final bool classColors;

  final bool textures;

  static const standard = AppStyle();

  @override
  AppStyle copyWith({bool? classColors, bool? textures}) =>
      AppStyle(classColors: classColors ?? this.classColors, textures: textures ?? this.textures);

  @override
  AppStyle lerp(ThemeExtension<AppStyle>? other, double t) {
    if (other is! AppStyle) return this;
    return t < 0.5 ? this : other;
  }

  @override
  bool operator ==(Object other) =>
      other is AppStyle && other.classColors == classColors && other.textures == textures;

  @override
  int get hashCode => Object.hash(classColors, textures);
}

extension AppStyleContext on BuildContext {
  AppStyle get appStyle => Theme.of(this).extension<AppStyle>() ?? AppStyle.standard;
}
