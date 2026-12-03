import 'package:flutter/gestures.dart' show kMiddleMouseButton;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/systems/system_terms_ref.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../data/desktop_workspace.dart';
import 'desktop_location.dart';

class DesktopTabStrip extends StatelessWidget {
  const DesktopTabStrip({super.key, required this.state, required this.workspace});

  final DesktopWorkspaceState state;
  final DesktopWorkspace workspace;

  static const height = 44.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final l10n = context.l10n;
    return Container(
      key: const Key('desktop-tabs'),
      height: height,
      padding: const EdgeInsets.fromLTRB(8, 6, 8, 0),
      decoration: BoxDecoration(
        color: tokens.obsidian,
        border: Border(bottom: BorderSide(color: tokens.rune)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, tab) in state.tabs.indexed)
            Flexible(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 220),
                child: DesktopTabItem(
                  tab: tab,
                  index: i,
                  active: i == state.active,
                  only: state.tabs.length == 1,
                  workspace: workspace,
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 6),
            child: IconButton(
              key: const Key('desktop-tab-new'),
              tooltip: l10n.desktopTabNew,
              visualDensity: VisualDensity.compact,
              onPressed: () => workspace.open(AppRoutes.home),
              icon: Icon(Icons.add, size: 18, color: tokens.boneMuted),
            ),
          ),
        ],
      ),
    );
  }
}

class DesktopTabItem extends ConsumerStatefulWidget {
  const DesktopTabItem({
    super.key,
    required this.tab,
    required this.index,
    required this.active,
    required this.only,
    required this.workspace,
  });

  final DesktopTab tab;
  final int index;
  final bool active;

  final bool only;
  final DesktopWorkspace workspace;

  @override
  ConsumerState<DesktopTabItem> createState() => DesktopTabItemState();
}

class DesktopTabItemState extends ConsumerState<DesktopTabItem> {
  final _menu = MenuController();
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final where = describeLocation(widget.tab.location, (id) => ref.watchGm(context, id), l10n);
    final label = desktopLocationLabel(ref, where);
    final active = widget.active;
    final id = widget.tab.id;
    final foreground = active ? tokens.bone : tokens.boneMuted;
    return MenuAnchor(
      controller: _menu,
      menuChildren: [
        MenuItemButton(
          key: const Key('desktop-tab-duplicate'),
          onPressed: () => widget.workspace.duplicate(id),
          child: Text(l10n.desktopTabDuplicate),
        ),
        MenuItemButton(
          key: const Key('desktop-tab-close-others'),
          onPressed: widget.only ? null : () => widget.workspace.closeOthers(id),
          child: Text(l10n.desktopTabCloseOthers),
        ),
        MenuItemButton(
          key: const Key('desktop-tab-close-menu'),
          shortcut: const SingleActivator(LogicalKeyboardKey.keyW, control: true),
          onPressed: () => widget.workspace.close(id),
          child: Text(l10n.desktopTabClose),
        ),
      ],
      child: Listener(
        onPointerDown: (event) {
          if (event.buttons == kMiddleMouseButton) widget.workspace.close(id);
        },
        child: MouseRegion(
          onEnter: (_) => setState(() => _hover = true),
          onExit: (_) => setState(() => _hover = false),
          child: Semantics(
            selected: active,
            button: true,
            label: label,
            child: Tooltip(
              message: label,
              waitDuration: const Duration(milliseconds: 700),
              excludeFromSemantics: true,
              child: Material(
                key: Key('desktop-tab-${widget.index}'),
                color: active
                    ? tokens.stoneRaised
                    : _hover
                    ? tokens.stone
                    : Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                  side: active ? BorderSide(color: tokens.rune) : BorderSide.none,
                ),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => widget.workspace.activate(widget.index),
                  onSecondaryTapUp: (details) => _menu.open(position: details.localPosition),
                  child: Padding(
                    padding: const EdgeInsets.only(left: 12, right: 4),
                    child: Row(
                      children: [
                        DesktopLocationIcon(
                          where,
                          size: 16,
                          color: active ? tokens.emberText : tokens.boneMuted,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            label,
                            key: Key('desktop-tab-label-${widget.index}'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: foreground,
                              fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                            ),
                          ),
                        ),
                        Opacity(
                          opacity: active || _hover ? 1 : 0,
                          child: IconButton(
                            key: Key('desktop-tab-close-${widget.index}'),
                            tooltip: l10n.desktopTabCloseTooltip,
                            visualDensity: VisualDensity.compact,
                            iconSize: 16,
                            onPressed: () => widget.workspace.close(id),
                            icon: Icon(Icons.close, color: foreground),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
