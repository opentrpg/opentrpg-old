import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

const paletteVariants = [Brightness.dark, Brightness.light];

String paletteName(AppPalette palette, Brightness brightness) =>
    '${palette.name} ${brightness == Brightness.dark ? 'oscura' : 'clara'}';

double hueDistance(double a, double b) {
  final d = (a - b).abs() % 360;
  return d > 180 ? 360 - d : d;
}
