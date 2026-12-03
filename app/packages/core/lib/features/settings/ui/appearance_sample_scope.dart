import 'package:flutter/widgets.dart';

import '../../../core/theme/typography.dart';

class AppearanceSampleScope extends InheritedWidget {
  const AppearanceSampleScope({
    super.key,
    required this.numeric,
    required this.name,
    required super.child,
  });

  final TextStyle numeric;

  final TextStyle name;

  static AppearanceSampleScope? _of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppearanceSampleScope>();

  static TextStyle numericOf(BuildContext context) =>
      _of(context)?.numeric ?? AppTypography.numeric;

  static TextStyle nameOf(BuildContext context) => _of(context)?.name ?? AppTypography.title();

  @override
  bool updateShouldNotify(AppearanceSampleScope oldWidget) =>
      numeric != oldWidget.numeric || name != oldWidget.name;
}
