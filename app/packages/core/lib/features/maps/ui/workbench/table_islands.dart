import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// A floating panel over the map: the raised surface of the set with its
/// hairline, no shadow (tone, not shadow). The islands of the map table and
/// what a game system floats beside them (the tools of a fight) share it.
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

/// Where the islands of the map table are, in the space of the table: the
/// maps (top left), the table and "Ver como jugadores" (top right) and the
/// tools (bottom). Null while an island is not on screen.
@immutable
class TableIslandsLayout {
  const TableIslandsLayout({this.maps, this.table, this.tools});

  final Rect? maps;
  final Rect? table;
  final Rect? tools;

  @override
  bool operator ==(Object other) =>
      other is TableIslandsLayout && other.maps == maps && other.table == table && other.tools == tools;

  @override
  int get hashCode => Object.hash(maps, table, tools);
}

/// What wraps the map table (the frame of a fight) hands the table this
/// notifier: the table tells where its islands are, so the windows floating
/// over the map open out of their way.
class TableIslands extends InheritedWidget {
  const TableIslands({super.key, required this.layout, required super.child});

  final ValueNotifier<TableIslandsLayout> layout;

  static ValueNotifier<TableIslandsLayout>? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<TableIslands>()?.layout;

  @override
  bool updateShouldNotify(TableIslands oldWidget) => oldWidget.layout != layout;
}
