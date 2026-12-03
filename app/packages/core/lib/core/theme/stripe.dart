import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

const stripeWidth = 4.0;

class StripeBorder extends RoundedRectangleBorder {
  const StripeBorder({
    required this.stripe,
    super.side,
    super.borderRadius = const BorderRadius.all(Radius.circular(10)),
  });

  final Color stripe;

  @override
  StripeBorder copyWith({BorderSide? side, BorderRadiusGeometry? borderRadius, Color? stripe}) =>
      StripeBorder(
        stripe: stripe ?? this.stripe,
        side: side ?? this.side,
        borderRadius: borderRadius ?? this.borderRadius,
      );

  @override
  StripeBorder scale(double t) =>
      StripeBorder(stripe: stripe, side: side.scale(t), borderRadius: borderRadius * t);

  @override
  void paint(Canvas canvas, Rect rect, {TextDirection? textDirection}) {
    canvas
      ..save()
      ..clipPath(getInnerPath(rect, textDirection: textDirection));
    final left = textDirection == TextDirection.rtl ? rect.right - stripeWidth : rect.left;
    canvas
      ..drawRect(Rect.fromLTWH(left, rect.top, stripeWidth, rect.height), Paint()..color = stripe)
      ..restore();
    super.paint(canvas, rect, textDirection: textDirection);
  }

  @override
  bool operator ==(Object other) =>
      other is StripeBorder && other.stripe == stripe && super == other;

  @override
  int get hashCode => Object.hash(stripe, super.hashCode);
}

class StripeBand extends StatelessWidget {
  const StripeBand({super.key, required this.stripe, required this.child, this.padding});

  final Color stripe;
  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.stoneRaised,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: stripe, width: stripeWidth),
            bottom: BorderSide(color: tokens.rune),
          ),
        ),
        child: Padding(
          padding: padding ?? const EdgeInsetsDirectional.fromSTEB(12, 4, 16, 4),
          child: DefaultTextStyle.merge(
            style: TextStyle(color: tokens.bone),
            child: child,
          ),
        ),
      ),
    );
  }
}
