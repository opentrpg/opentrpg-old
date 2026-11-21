import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../theme/components.dart' show navigationBarMaxTextScale;
import '../theme/tokens.dart';

/// Window widths at which the layout changes (Material 3 window classes).
abstract final class AdaptiveBreakpoints {
  /// From here a [NavigationRail] replaces the bottom bar (expanded width).
  static const double rail = 840;

  /// From here the campaign views show the list and the detail side by side
  /// (large width): characters, lore and maps.
  static const double twoPanes = 1200;

  /// Whether the window of [context] is wide enough for the rail.
  static bool usesRail(BuildContext context) => MediaQuery.sizeOf(context).width >= rail;

  /// Whether the window of [context] is wide enough for two panes.
  static bool usesTwoPanes(BuildContext context) => MediaQuery.sizeOf(context).width >= twoPanes;
}

/// One destination of an [AdaptiveScaffold]: the same [key], [icon] and
/// [label] in the bottom bar and in the rail.
class AdaptiveDestination {
  const AdaptiveDestination({this.key, required this.icon, required this.label});

  /// Key of the destination in the bar, and of its icon in the rail, so the
  /// same finder taps it in both.
  final Key? key;
  final Widget icon;
  final String label;
}

/// A [Scaffold] whose navigation follows the window: a bottom
/// [NavigationBar] on phones and a [NavigationRail] on the left from
/// [AdaptiveBreakpoints.rail] (tablets in landscape and the desktop). Without
/// [destinations] there is no navigation at all.
///
/// Both cap their text scale at [navigationBarMaxTextScale], so no label
/// breaks into two lines at 1.3x; the rest of the screen keeps the system's.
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

  /// Key of the [NavigationBar] (phones).
  final Key? barKey;

  /// Key of the [NavigationRail] (wide windows).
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

/// Builds the detail of the item [id] of a [ListDetailLayout].
typedef ListDetailBuilder = Widget Function(BuildContext context, String id);

/// A list and the detail of its selected item. From
/// [AdaptiveBreakpoints.twoPanes] both are shown side by side: the list at
/// [listWidth] on the left and the detail (or [placeholder]) filling the rest,
/// in a navigator of its own so its app bar has no back arrow. Narrower, only
/// the list is shown and opening an item pushes its page ([openListDetail]).
class ListDetailLayout extends StatefulWidget {
  const ListDetailLayout({
    super.key,
    required this.list,
    required this.detailBuilder,
    required this.placeholder,
    this.listWidth = 420,
  });

  final Widget list;
  final ListDetailBuilder detailBuilder;

  /// What the detail pane says while nothing is selected.
  final String placeholder;
  final double listWidth;

  @override
  State<ListDetailLayout> createState() => _ListDetailLayoutState();
}

class _ListDetailLayoutState extends State<ListDetailLayout> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    if (!AdaptiveBreakpoints.usesTwoPanes(context)) return widget.list;
    final selected = _selected;
    final tokens = context.tokens;
    return ListDetailScope(
      selected: selected,
      onSelect: (id) => setState(() => _selected = id),
      child: Row(
        key: const Key('two-panes'),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(width: widget.listWidth, child: widget.list),
          VerticalDivider(width: 1, thickness: 1, color: tokens.rune),
          Expanded(
            child: KeyedSubtree(
              key: const Key('detail-pane'),
              child: selected == null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          widget.placeholder,
                          key: const Key('detail-pane-empty'),
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyLarge
                              ?.copyWith(color: tokens.boneMuted),
                        ),
                      ),
                    )
                  // Its floating buttons would share the hero tag of the
                  // list's: the detail takes no part in page transitions.
                  : ClipRect(
                      child: HeroMode(
                        enabled: false,
                        child: Navigator(
                          key: ValueKey('detail-$selected'),
                          pages: [
                            MaterialPage<void>(
                              key: ValueKey(selected),
                              child: widget.detailBuilder(context, selected),
                            ),
                          ],
                          onDidRemovePage: (_) => setState(() => _selected = null),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The selection of the [ListDetailLayout] above, when it shows two panes.
class ListDetailScope extends InheritedWidget {
  const ListDetailScope({
    super.key,
    required this.selected,
    required this.onSelect,
    required super.child,
  });

  final String? selected;
  final ValueChanged<String> onSelect;

  static ListDetailScope? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ListDetailScope>();

  @override
  bool updateShouldNotify(ListDetailScope oldWidget) => oldWidget.selected != selected;
}

/// Opens the item [id]: in the detail pane when two panes are shown, else
/// by pushing [location].
void openListDetail(BuildContext context, {required String id, required String location}) {
  final scope = ListDetailScope.maybeOf(context);
  if (scope != null) {
    scope.onSelect(id);
  } else {
    context.push(location);
  }
}

/// Whether [id] is the item shown in the detail pane.
bool isListDetailSelected(BuildContext context, String id) =>
    ListDetailScope.maybeOf(context)?.selected == id;
