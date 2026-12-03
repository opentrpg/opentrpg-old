import 'package:material_ui/material_ui.dart';

import 'app_style.dart';
import 'stripe.dart';
import 'tokens.dart';

class StyledCard extends StatelessWidget {
  const StyledCard({
    super.key,
    required this.child,
    this.margin,
    this.padding,
    this.onTap,
    this.stripe,
  });

  final Widget child;
  final EdgeInsetsGeometry? margin;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;

  final Color? stripe;

  static Color fillOf(AppTokens tokens, StyleTokens style, {bool striped = false}) =>
      style.cardFilled || striped ? tokens.stoneRaised : Colors.transparent;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final style = context.styleTokens;
    final striped = stripe != null;
    final radius = BorderRadius.circular(style.cardRadius);
    final side = style.cardFilled || striped
        ? BorderSide.none
        : BorderSide(color: tokens.rune.withValues(alpha: 0.8));
    final shape = striped
        ? StripeBorder(stripe: stripe!, side: side, borderRadius: radius)
        : RoundedRectangleBorder(borderRadius: radius, side: side);
    Widget content = child;
    final inset = padding;
    if (striped || inset != null) {
      content = Padding(
        padding: (inset ?? EdgeInsets.zero).add(
          EdgeInsetsDirectional.only(start: striped ? stripeWidth : 0),
        ),
        child: content,
      );
    }
    if (onTap != null) content = InkWell(onTap: onTap, child: content);
    return Padding(
      padding: margin ?? Theme.of(context).cardTheme.margin ?? const EdgeInsets.all(4),
      child: Material(
        color: fillOf(tokens, style, striped: striped),
        shape: shape,
        clipBehavior: Clip.antiAlias,
        child: content,
      ),
    );
  }
}
