import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract final class AlertScreens {
  static String approvals(String campaignId) => 'approvals:${campaignId.toLowerCase()}';

  static String messages(String campaignId) => 'messages:${campaignId.toLowerCase()}';

  static String shops(String campaignId) => 'shops:${campaignId.toLowerCase()}';

  static String combat(String campaignId) => 'combat:${campaignId.toLowerCase()}';
}

class OpenAlertScreens extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() => const {};

  bool isOpen(String screen) => (state[screen] ?? 0) > 0;

  void open(String screen) => state = {...state, screen: (state[screen] ?? 0) + 1};

  void close(String screen) {
    final count = (state[screen] ?? 0) - 1;
    state = {
      for (final e in state.entries)
        if (e.key != screen) e.key: e.value,
      if (count > 0) screen: count,
    };
  }
}

final openAlertScreensProvider = NotifierProvider<OpenAlertScreens, Map<String, int>>(
  OpenAlertScreens.new,
);

class AlertScreenMarker extends ConsumerStatefulWidget {
  const AlertScreenMarker({super.key, required this.screen, required this.child});

  final String screen;
  final Widget child;

  @override
  ConsumerState<AlertScreenMarker> createState() => _AlertScreenMarkerState();
}

class _AlertScreenMarkerState extends ConsumerState<AlertScreenMarker> {
  late final OpenAlertScreens _screens;
  late final String _screen;

  @override
  void initState() {
    super.initState();
    _screens = ref.read(openAlertScreensProvider.notifier);
    _screen = widget.screen;
    Future.microtask(() => _apply(() => _screens.open(_screen)));
  }

  @override
  void dispose() {
    final screens = _screens;
    final screen = _screen;
    Future.microtask(() => _apply(() => screens.close(screen)));
    super.dispose();
  }

  static void _apply(void Function() change) {
    try {
      change();
    } catch (_) {
      return;
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
