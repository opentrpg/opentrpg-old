import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

import 'icons.dart';

class AppIcon extends StatelessWidget {
  const AppIcon(this.icon, {super.key, this.size, this.color, this.semanticLabel});

  final AppIcons icon;

  final double? size;
  final Color? color;
  final String? semanticLabel;

  static const double defaultSize = 24;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final dimension = size ?? theme.size ?? defaultSize;
    final tint = color ?? theme.color;
    Widget fallback() =>
        Icon(icon.fallback, size: dimension, color: tint, semanticLabel: semanticLabel);
    return SizedBox.square(
      dimension: dimension,
      child: Center(
        child: SvgPicture.asset(
          icon.assetPath,
          width: dimension,
          height: dimension,
          colorFilter: tint == null ? null : ColorFilter.mode(tint, BlendMode.srcIn),
          semanticsLabel: semanticLabel,
          excludeFromSemantics: semanticLabel == null,
          placeholderBuilder: (_) => SizedBox.square(dimension: dimension),
          errorBuilder: (context, error, stackTrace) => fallback(),
        ),
      ),
    );
  }
}
