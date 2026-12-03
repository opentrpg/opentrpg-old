import 'package:flutter/widgets.dart';

import '../../../core/theme/typography.dart';

class AppearanceSampleScope extends InheritedWidget {
  const AppearanceSampleScope({super.key, required this.numeric, required super.child});

  final TextStyle numeric;

  static TextStyle numericOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppearanceSampleScope>()?.numeric ??
      AppTypography.numeric;

  @override
  bool updateShouldNotify(AppearanceSampleScope oldWidget) => numeric != oldWidget.numeric;
}
