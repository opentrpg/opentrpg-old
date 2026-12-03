import 'package:flutter/widgets.dart';

import 'table_islands.dart';

class IslandsReporter {
  final maps = GlobalKey();
  final table = GlobalKey();
  final tools = GlobalKey();

  void report(BuildContext context, GlobalKey stackKey, bool Function() isMounted) {
    final islands = TableIslands.maybeOf(context);
    if (islands == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!isMounted()) return;
      final stack = stackKey.currentContext?.findRenderObject();
      if (stack is! RenderBox || !stack.hasSize) return;
      Rect? rectOf(GlobalKey key) {
        final box = key.currentContext?.findRenderObject();
        if (box is! RenderBox || !box.hasSize || !box.attached) return null;
        return box.localToGlobal(Offset.zero, ancestor: stack) & box.size;
      }

      islands.value = TableIslandsLayout(
        maps: rectOf(maps),
        table: rectOf(table),
        tools: rectOf(tools),
      );
    });
  }
}
