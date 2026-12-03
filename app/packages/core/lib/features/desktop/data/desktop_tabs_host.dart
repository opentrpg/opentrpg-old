import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class DesktopNavigatorSlot {
  GlobalKey<NavigatorState>? key;
}

final desktopNavigatorSlotProvider = Provider<DesktopNavigatorSlot>(
  (ref) => DesktopNavigatorSlot(),
);

abstract interface class DesktopTabsHost {
  void open(String location, {bool newTab = false});
}

class DesktopShellScope extends InheritedWidget {
  const DesktopShellScope({super.key, required this.host, required super.child});

  final DesktopTabsHost host;

  static DesktopTabsHost? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DesktopShellScope>()?.host;

  @override
  bool updateShouldNotify(DesktopShellScope oldWidget) => oldWidget.host != host;
}

void openLocation(BuildContext context, String location, {bool newTab = false}) {
  final host = DesktopShellScope.maybeOf(context);
  if (newTab && host != null) {
    host.open(location, newTab: true);
    return;
  }
  context.push(location);
}
