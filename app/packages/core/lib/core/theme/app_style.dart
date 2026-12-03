import 'package:material_ui/material_ui.dart';

import 'style_tokens.dart';

export 'style_tokens.dart';

@immutable
class AppStyle extends ThemeExtension<AppStyle> {
  const AppStyle({
    this.kind = AppStyleKind.notebook,
    this.classColors = true,
    this.textures = true,
  });

  final AppStyleKind kind;

  final bool classColors;

  final bool textures;

  static const standard = AppStyle();

  StyleTokens get tokens => StyleTokens.of(kind);

  @override
  AppStyle copyWith({AppStyleKind? kind, bool? classColors, bool? textures}) => AppStyle(
    kind: kind ?? this.kind,
    classColors: classColors ?? this.classColors,
    textures: textures ?? this.textures,
  );

  @override
  AppStyle lerp(ThemeExtension<AppStyle>? other, double t) {
    if (other is! AppStyle) return this;
    return t < 0.5 ? this : other;
  }

  @override
  bool operator ==(Object other) =>
      other is AppStyle &&
      other.kind == kind &&
      other.classColors == classColors &&
      other.textures == textures;

  @override
  int get hashCode => Object.hash(kind, classColors, textures);
}

extension AppStyleContext on BuildContext {
  AppStyle get appStyle => Theme.of(this).extension<AppStyle>() ?? AppStyle.standard;

  StyleTokens get styleTokens => appStyle.tokens;
}
