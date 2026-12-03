import 'package:flutter/gestures.dart' show kMiddleMouseButton;
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';

bool desktopWantsNewTab() => HardwareKeyboard.instance.isControlPressed;

class DesktopSidebarItem extends StatefulWidget {
  const DesktopSidebarItem({
    super.key,
    required this.itemKey,
    required this.icon,
    required this.label,
    required this.folded,
    required this.selected,
    required this.onOpen,
    this.tooltip,
    this.menu = true,
  });

  final Key itemKey;
  final Widget icon;
  final String label;
  final String? tooltip;
  final bool folded;
  final bool selected;
  final ValueChanged<bool> onOpen;

  final bool menu;

  @override
  State<DesktopSidebarItem> createState() => DesktopSidebarItemState();
}

class DesktopSidebarItemState extends State<DesktopSidebarItem> {
  final _menu = MenuController();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final selected = widget.selected;
    final iconColor = selected ? tokens.emberText : tokens.boneMuted;
    final tile = Material(
      color: selected ? tokens.ember.withValues(alpha: 0.18) : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        key: widget.itemKey,
        borderRadius: BorderRadius.circular(8),
        onTap: () => widget.onOpen(desktopWantsNewTab()),
        onSecondaryTapUp: widget.menu
            ? (details) => _menu.open(position: details.localPosition)
            : null,
        child: SizedBox(
          height: 38,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                IconTheme.merge(
                  data: IconThemeData(color: iconColor),
                  child: widget.icon,
                ),
                if (!widget.folded) ...[
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: selected ? tokens.bone : tokens.bone.withValues(alpha: 0.86),
                        fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
    final item = Semantics(
      selected: selected,
      child: Listener(
        onPointerDown: (event) {
          if (event.buttons == kMiddleMouseButton) widget.onOpen(true);
        },
        child: widget.folded || widget.tooltip != null
            ? Tooltip(
                message: widget.tooltip ?? widget.label,
                waitDuration: const Duration(milliseconds: 300),
                child: tile,
              )
            : tile,
      ),
    );
    if (!widget.menu) return Padding(padding: const EdgeInsets.only(bottom: 2), child: item);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: MenuAnchor(
        controller: _menu,
        menuChildren: [
          MenuItemButton(
            onPressed: () => widget.onOpen(false),
            child: Text(l10n.desktopItemOpenHere),
          ),
          MenuItemButton(
            key: const Key('desktop-nav-new-tab'),
            onPressed: () => widget.onOpen(true),
            child: Text(l10n.desktopItemOpenNewTab),
          ),
        ],
        child: item,
      ),
    );
  }
}
