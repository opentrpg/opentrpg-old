import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import 'motion_settings.dart';

const pageTransitionDuration = Duration(milliseconds: 200);

const pageTransitionOffset = 12.0;

Widget fadeSlideTransition(BuildContext context, Animation<double> animation, Widget child) {
  if (MotionScope.reducedOf(context)) return child;
  final curved = animation.drive(CurveTween(curve: Curves.easeOutCubic));
  return FadeTransition(
    opacity: curved,
    child: AnimatedBuilder(
      animation: curved,
      child: child,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, pageTransitionOffset * (1 - curved.value)),
        child: child,
      ),
    ),
  );
}

CustomTransitionPage<T> fadeSlidePage<T>({
  required LocalKey key,
  required Widget child,
  String? name,
  Object? arguments,
}) => CustomTransitionPage<T>(
  key: key,
  name: name,
  arguments: arguments,
  child: child,
  transitionDuration: pageTransitionDuration,
  reverseTransitionDuration: pageTransitionDuration,
  transitionsBuilder: (context, animation, secondaryAnimation, child) =>
      fadeSlideTransition(context, animation, child),
);

class FadeSlidePageTransitionsBuilder extends PageTransitionsBuilder {
  const FadeSlidePageTransitionsBuilder();

  @override
  Duration get transitionDuration => pageTransitionDuration;

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => fadeSlideTransition(context, animation, child);
}
