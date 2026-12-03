import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../theme/tokens.dart';
import 'adaptive_scaffold.dart';

typedef ListDetailBuilder = Widget Function(BuildContext context, String id);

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

void openListDetail(BuildContext context, {required String id, required String location}) {
  final scope = ListDetailScope.maybeOf(context);
  if (scope != null) {
    scope.onSelect(id);
  } else {
    context.push(location);
  }
}

bool isListDetailSelected(BuildContext context, String id) =>
    ListDetailScope.maybeOf(context)?.selected == id;
