import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/row_icon.dart';

import 'rule_icons.dart';

String _id(String? value) => (value ?? '').trim().toLowerCase();

Widget? _glyph(AppIcons? icon, Key key, double size, Color? color) =>
    icon == null ? null : AppIcon(icon, key: key, size: size, color: color);

Widget? conditionGlyph(String? index, {double size = 16, Color? color}) =>
    _glyph(conditionIcon(index), Key('condition-icon-${_id(index)}'), size, color);

Widget? damageTypeGlyph(String? type, {double size = 16, Color? color}) =>
    _glyph(damageTypeIcon(type), Key('damage-type-icon-${_id(type)}'), size, color);

Widget? conditionRowIcon(String? index) => switch (conditionIcon(index)) {
  final icon? => RowIcon(icon, key: Key('condition-row-icon-${_id(index)}')),
  null => null,
};

class WithGlyph extends StatelessWidget {
  const WithGlyph({super.key, required this.glyph, required this.child});

  final Widget? glyph;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final icon = glyph;
    if (icon == null) return child;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        icon,
        const SizedBox(width: 4),
        Flexible(child: child),
      ],
    );
  }
}
