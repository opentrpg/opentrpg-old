import 'package:flutter/widgets.dart';

class TableShortcutHint {
  const TableShortcutHint({required this.keyLabel, required this.label, required this.group});

  final String keyLabel;
  final String label;
  final String group;
}

class TableShortcutHints extends InheritedWidget {
  const TableShortcutHints({super.key, required this.hints, required super.child});

  final List<TableShortcutHint> hints;

  static List<TableShortcutHint> of(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TableShortcutHints>()?.hints ?? const [];

  @override
  bool updateShouldNotify(TableShortcutHints oldWidget) => oldWidget.hints != hints;
}
