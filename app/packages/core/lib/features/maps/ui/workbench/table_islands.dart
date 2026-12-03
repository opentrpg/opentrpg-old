import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/tokens.dart';

class TableIsland extends StatelessWidget {
  const TableIsland({super.key, required this.child, this.padding = const EdgeInsets.all(8)});

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return Material(
      color: tokens.stoneRaised.withValues(alpha: 0.94),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: tokens.rune.withValues(alpha: 0.8)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(padding: padding, child: child),
    );
  }
}

@immutable
class TableIslandsLayout {
  const TableIslandsLayout({this.maps, this.table, this.tools});

  final Rect? maps;
  final Rect? table;
  final Rect? tools;

  @override
  bool operator ==(Object other) =>
      other is TableIslandsLayout &&
      other.maps == maps &&
      other.table == table &&
      other.tools == tools;

  @override
  int get hashCode => Object.hash(maps, table, tools);
}

class TableIslands extends InheritedWidget {
  const TableIslands({super.key, required this.layout, required super.child});

  final ValueNotifier<TableIslandsLayout> layout;

  static ValueNotifier<TableIslandsLayout>? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TableIslands>()?.layout;

  @override
  bool updateShouldNotify(TableIslands oldWidget) => oldWidget.layout != layout;
}
