import 'package:material_ui/material_ui.dart';

import '../theme/components.dart' show navigationBarMaxTextScale;
import '../theme/tokens.dart';

export 'list_detail_layout.dart';

abstract final class AdaptiveBreakpoints {
  static const double rail = 840;

  static const double twoPanes = 1200;

  static bool usesRail(BuildContext context) => MediaQuery.sizeOf(context).width >= rail;

  static bool usesTwoPanes(BuildContext context) => MediaQuery.sizeOf(context).width >= twoPanes;
}

class AdaptiveDestination {
  const AdaptiveDestination({this.key, required this.icon, required this.label});

  final Key? key;
  final Widget icon;
  final String label;
}

class AdaptiveScaffold extends StatelessWidget {
  const AdaptiveScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.destinations,
    this.selectedIndex = 0,
    this.onDestinationSelected,
    this.barKey,
    this.railKey,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final List<AdaptiveDestination>? destinations;
  final int selectedIndex;
  final ValueChanged<int>? onDestinationSelected;

  final Key? barKey;

  final Key? railKey;

  @override
  Widget build(BuildContext context) {
    final destinations = this.destinations;
    if (destinations == null || destinations.isEmpty) {
      return Scaffold(appBar: appBar, body: body);
    }
    if (!AdaptiveBreakpoints.usesRail(context)) {
      return Scaffold(
        appBar: appBar,
        body: body,
        bottomNavigationBar: MediaQuery.withClampedTextScaling(
          maxScaleFactor: navigationBarMaxTextScale,
          child: NavigationBar(
            key: barKey,
            selectedIndex: selectedIndex,
            onDestinationSelected: onDestinationSelected,
            destinations: [
              for (final d in destinations)
                NavigationDestination(key: d.key, icon: d.icon, label: d.label),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      appBar: appBar,
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          MediaQuery.withClampedTextScaling(
            maxScaleFactor: navigationBarMaxTextScale,
            child: NavigationRail(
              key: railKey,
              selectedIndex: selectedIndex,
              onDestinationSelected: onDestinationSelected,
              groupAlignment: -1,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: KeyedSubtree(key: d.key, child: d.icon),
                    label: Text(d.label),
                  ),
              ],
            ),
          ),
          VerticalDivider(width: 1, thickness: 1, color: context.tokens.rune),
          Expanded(child: body),
        ],
      ),
    );
  }
}
