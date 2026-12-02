import 'dart:async';

import 'package:flutter/gestures.dart' show kMiddleMouseButton;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/theme/tokens.dart';
import '../../activity/dm_feed_overlay.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import '../data/desktop_workspace.dart';
import 'desktop_location.dart';

/// Signed in on a computer ([desktopUiProvider]), the [DesktopShell];
/// otherwise [child], the router of the app (server, sign in, the phone).
class DesktopGate extends ConsumerWidget {
  const DesktopGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(desktopUiProvider)) return child;
    final auth = ref.watch(authControllerProvider);
    if (auth is! AuthSignedIn) return child;
    return DesktopShell(key: ValueKey(auth.user.id), userId: auth.user.id);
  }
}

/// The router of one tab, its focus and what it listens to.
class _TabRouter {
  _TabRouter._(this.router, this.scope, this._refresh, this._subscriptions, this._listener);

  factory _TabRouter.create(WidgetRef ref, DesktopTab tab, void Function(String) onMoved) {
    final refresh = ValueNotifier<int>(0);
    final subscriptions = [
      for (final provider in appRouterRefreshProviders)
        ref.listenManual(provider, (_, _) => refresh.value++),
    ];
    final router = createAppRouter(
      read: ref.read,
      initialLocation: tab.location,
      refresh: refresh,
      systems: ref.read(gameSystemsProvider),
    );
    void listener() {
      final location = router.state.uri.toString();
      // Not while the router builds: the workspace is a provider.
      scheduleMicrotask(() => onMoved(location));
    }

    router.routerDelegate.addListener(listener);
    return _TabRouter._(
      router,
      FocusScopeNode(debugLabel: 'tab ${tab.id}'),
      refresh,
      subscriptions,
      listener,
    );
  }

  final GoRouter router;

  /// The focus of the tab: it comes back where it was when the tab returns
  /// to the front.
  final FocusScopeNode scope;
  final ValueNotifier<int> _refresh;
  final List<ProviderSubscription<Object?>> _subscriptions;
  final VoidCallback _listener;

  void dispose() {
    router.routerDelegate.removeListener(_listener);
    for (final subscription in _subscriptions) {
      subscription.close();
    }
    router.dispose();
    _refresh.dispose();
    scope.dispose();
  }
}

/// The interface of a computer: a sidebar on the left (Campañas, the
/// sections of the campaign in use, Compendio, Dados, Biblioteca, Perfil) and
/// tabs over the pages, each with its own router, so a map, a sheet and the
/// lore stay open side by side and keep where they were.
///
/// A click on the sidebar opens there in the tab in front; Ctrl + click, the
/// middle button or its menu (right click) opens a new tab. Keys: Ctrl+T new
/// tab, Ctrl+W close it, Ctrl+Tab and Ctrl+Mayús+Tab go through them,
/// Ctrl+1…9 go to one, Ctrl+B folds the sidebar.
class DesktopShell extends ConsumerStatefulWidget {
  const DesktopShell({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<DesktopShell> createState() => _DesktopShellState();
}

class _DesktopShellState extends ConsumerState<DesktopShell> implements DesktopTabsHost {
  final _routers = <String, _TabRouter>{};
  final _focus = FocusNode(debugLabel: 'desktop-shell');
  String? _front;

  NotifierProvider<DesktopWorkspace, DesktopWorkspaceState> get _provider =>
      desktopWorkspaceProvider(widget.userId);

  DesktopWorkspace get _workspace => ref.read(_provider.notifier);

  _TabRouter _routerOf(DesktopTab tab) => _routers.putIfAbsent(
    tab.id,
    () => _TabRouter.create(ref, tab, (location) {
      if (mounted) _workspace.moved(tab.id, location);
    }),
  );

  @override
  void dispose() {
    for (final router in _routers.values) {
      router.dispose();
    }
    _focus.dispose();
    super.dispose();
  }

  @override
  void open(String location, {bool newTab = false}) {
    if (newTab) {
      _workspace.open(location);
      return;
    }
    _routers[ref.read(_provider).current.id]?.router.go(location);
  }

  /// Disposes the routers of the tabs that closed and, when another tab came
  /// to the front, gives it back its focus.
  void _sync(DesktopWorkspaceState state) {
    final open = {for (final tab in state.tabs) tab.id};
    for (final id in _routers.keys.where((id) => !open.contains(id)).toList()) {
      final closed = _routers.remove(id)!;
      // After the frame: the router may still be in the tree being replaced.
      WidgetsBinding.instance.addPostFrameCallback((_) => closed.dispose());
    }
    final front = state.current.id;
    if (_front != front) {
      _front = front;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && _front == front) _routers[front]?.scope.requestFocus();
      });
    }
  }

  Map<ShortcutActivator, VoidCallback> _keys(DesktopWorkspaceState state) => {
    const SingleActivator(LogicalKeyboardKey.keyT, control: true): () =>
        _workspace.open(AppRoutes.home),
    const SingleActivator(LogicalKeyboardKey.keyW, control: true): () =>
        _workspace.close(state.current.id),
    const SingleActivator(LogicalKeyboardKey.tab, control: true): _workspace.next,
    const SingleActivator(LogicalKeyboardKey.tab, control: true, shift: true): _workspace.previous,
    const SingleActivator(LogicalKeyboardKey.keyB, control: true): _workspace.toggleSidebar,
    for (final (i, key) in const [
      LogicalKeyboardKey.digit1,
      LogicalKeyboardKey.digit2,
      LogicalKeyboardKey.digit3,
      LogicalKeyboardKey.digit4,
      LogicalKeyboardKey.digit5,
      LogicalKeyboardKey.digit6,
      LogicalKeyboardKey.digit7,
      LogicalKeyboardKey.digit8,
      LogicalKeyboardKey.digit9,
    ].indexed)
      SingleActivator(key, control: true): () =>
          _workspace.activate(i == 8 ? state.tabs.length - 1 : i),
  };

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(_provider);
    final tokens = context.tokens;
    _sync(state);
    final front = _routerOf(state.current);
    ref.read(desktopNavigatorSlotProvider).key = front.router.routerDelegate.navigatorKey;
    return DesktopShellScope(
      host: this,
      child: Overlay.wrap(
        child: CallbackShortcuts(
          bindings: _keys(state),
          child: Focus(
            focusNode: _focus,
            autofocus: true,
            child: Material(
              key: const Key('desktop-shell'),
              color: tokens.obsidian,
              child: Stack(
                children: [
                  Positioned.fill(child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Sidebar(state: state, workspace: _workspace, host: this),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _TabStrip(state: state, workspace: _workspace),
                        Expanded(
                          child: IndexedStack(
                            index: state.active,
                            children: [
                              for (final (i, tab) in state.tabs.indexed)
                                KeyedSubtree(
                                  key: ValueKey(tab.id),
                                  child: TickerMode(
                                    enabled: i == state.active,
                                    child: FocusScope(
                                      node: _routerOf(tab).scope,
                                      child: Router.withConfig(config: _routerOf(tab).router),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              )),
                  if (state.campaignId case final campaignId?)
                    if (ref.watch(campaignDetailControllerProvider(campaignId)).value?.myRole.isAtLeastDm ?? false)
                      Positioned(right: 0, bottom: 0, child: DmFeedOverlay(campaignId: campaignId)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Whether the click that is ending asks for a new tab (Ctrl held).
bool _wantsNewTab() => HardwareKeyboard.instance.isControlPressed;

// -- Tabs ----------------------------------------------------------------------

class _TabStrip extends StatelessWidget {
  const _TabStrip({required this.state, required this.workspace});

  final DesktopWorkspaceState state;
  final DesktopWorkspace workspace;

  static const height = 44.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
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
                child: _Tab(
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
              tooltip: 'Pestaña nueva (Ctrl+T)',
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

class _Tab extends ConsumerStatefulWidget {
  const _Tab({
    required this.tab,
    required this.index,
    required this.active,
    required this.only,
    required this.workspace,
  });

  final DesktopTab tab;
  final int index;
  final bool active;

  /// The only tab: closing it leaves Campañas, so "Cerrar las demás" goes.
  final bool only;
  final DesktopWorkspace workspace;

  @override
  ConsumerState<_Tab> createState() => _TabState();
}

class _TabState extends ConsumerState<_Tab> {
  final _menu = MenuController();
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final where = describeLocation(widget.tab.location);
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
          child: const Text('Duplicar'),
        ),
        MenuItemButton(
          key: const Key('desktop-tab-close-others'),
          onPressed: widget.only ? null : () => widget.workspace.closeOthers(id),
          child: const Text('Cerrar las demás'),
        ),
        MenuItemButton(
          key: const Key('desktop-tab-close-menu'),
          shortcut: const SingleActivator(LogicalKeyboardKey.keyW, control: true),
          onPressed: () => widget.workspace.close(id),
          child: const Text('Cerrar'),
        ),
      ],
      child: Listener(
        // The middle button closes, as in a browser.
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
                        // Kept in place (only hidden) so the words do not jump.
                        Opacity(
                          opacity: active || _hover ? 1 : 0,
                          child: IconButton(
                            key: Key('desktop-tab-close-${widget.index}'),
                            tooltip: 'Cerrar (Ctrl+W)',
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

// -- Sidebar -------------------------------------------------------------------

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.state, required this.workspace, required this.host});

  final DesktopWorkspaceState state;
  final DesktopWorkspace workspace;
  final DesktopTabsHost host;

  static const width = 248.0;
  static const foldedWidth = 64.0;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final folded = state.collapsed;
    final here = describeLocation(state.current.location);
    final campaignId = state.campaignId;
    final campaign = campaignId == null
        ? null
        : ref.watch(campaignDetailControllerProvider(campaignId)).value;
    final invitations = ref.watch(myInvitationsControllerProvider).value?.length ?? 0;
    final user = switch (ref.watch(authControllerProvider)) {
      AuthSignedIn(:final user) => user,
      _ => null,
    };

    Widget item(
      String key,
      AppIcons icon,
      String label,
      String location,
      DesktopPlace place, {
      Widget? iconWidget,
    }) => _SidebarItem(
      itemKey: Key('desktop-nav-$key'),
      icon: iconWidget ?? AppIcon(icon, size: 20),
      label: label,
      folded: folded,
      selected:
          here.place == place && (place.index > DesktopPlace.profile.index
              ? here.campaignId == campaignId
              : true),
      onOpen: (newTab) => host.open(location, newTab: newTab),
    );

    final role = campaign?.myRole;
    return AnimatedContainer(
      key: const Key('desktop-sidebar'),
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      width: folded ? foldedWidth : width,
      decoration: BoxDecoration(
        color: tokens.stone,
        border: Border(right: BorderSide(color: tokens.rune)),
      ),
      // Laid out at its final width while the width animates, and clipped:
      // the words never squeeze into the folded bar.
      clipBehavior: Clip.hardEdge,
      child: OverflowBox(
        alignment: Alignment.centerLeft,
        minWidth: (folded ? foldedWidth : width) - 1,
        maxWidth: (folded ? foldedWidth : width) - 1,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
              children: [
                item(
                  'campaigns',
                  AppIcons.castle,
                  'Campañas',
                  AppRoutes.home,
                  DesktopPlace.campaigns,
                  // A count waits for your decision: the gold of the badge.
                  iconWidget: ReservedGold(
                    reason: GoldReason.pending,
                    child: Badge(
                      isLabelVisible: invitations > 0,
                      label: Text('$invitations'),
                      child: const AppIcon(AppIcons.castle, size: 20),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                _CampaignPicker(
                  campaign: campaign,
                  folded: folded,
                  onPick: workspace.pickCampaign,
                  onAll: () => host.open(AppRoutes.home),
                ),
                if (campaignId != null && role != null) ...[
                  const SizedBox(height: 4),
                  if (role.isAtLeastDm)
                    item(
                      'role',
                      AppIcons.crown,
                      'Mesa del DM',
                      AppRoutes.campaignDmView(campaignId),
                      DesktopPlace.role,
                    )
                  else
                    item(
                      'role',
                      AppIcons.hood,
                      'Mi sesión',
                      AppRoutes.campaignPlayerView(campaignId),
                      DesktopPlace.role,
                    ),
                  if (role.isAtLeastDm)
                    item(
                      'table',
                      AppIcons.screen,
                      'Mesa',
                      AppRoutes.campaignTable(campaignId),
                      DesktopPlace.table,
                    ),
                  for (final section in CampaignSection.values)
                    item(
                      section.path,
                      section.icon,
                      section == CampaignSection.library ? 'Documentos' : section.label,
                      AppRoutes.campaignSection(campaignId, section),
                      placeOfSection(section),
                    ),
                ],
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  child: Divider(height: 1, color: tokens.rune),
                ),
                item(
                  'compendium',
                  AppIcons.book,
                  'Compendio',
                  campaignId == null
                      ? AppRoutes.compendium
                      : AppRoutes.campaignCompendium(campaignId),
                  DesktopPlace.compendium,
                ),
                item('dice', AppIcons.d20, 'Dados', AppRoutes.dice, DesktopPlace.dice),
                item(
                  'library',
                  AppIcons.scroll,
                  'Biblioteca',
                  AppRoutes.library,
                  DesktopPlace.library,
                ),
              ],
            ),
          ),
          Divider(height: 1, color: tokens.rune),
          Padding(
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                item(
                  'profile',
                  AppIcons.hood,
                  user?.displayName ?? 'Perfil',
                  AppRoutes.profile,
                  DesktopPlace.profile,
                ),
                _SidebarItem(
                  itemKey: const Key('desktop-nav-fold'),
                  icon: Icon(folded ? Icons.chevron_right : Icons.chevron_left, size: 20),
                  label: 'Plegar la barra',
                  tooltip: folded ? 'Desplegar la barra (Ctrl+B)' : 'Plegar la barra (Ctrl+B)',
                  folded: folded,
                  selected: false,
                  onOpen: (_) => workspace.toggleSidebar(),
                  menu: false,
                ),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }
}

/// The campaign the sidebar shows, and the menu to change it.
class _CampaignPicker extends ConsumerWidget {
  const _CampaignPicker({
    required this.campaign,
    required this.folded,
    required this.onPick,
    required this.onAll,
  });

  final CampaignDetail? campaign;
  final bool folded;
  final ValueChanged<String> onPick;
  final VoidCallback onAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final campaigns = ref.watch(campaignsControllerProvider).value ?? const [];
    final name = campaign?.name ?? 'Elige una campaña';
    return MenuAnchor(
      menuChildren: [
        for (final c in campaigns)
          MenuItemButton(
            key: Key('desktop-campaign-${c.id}'),
            onPressed: () => onPick(c.id),
            leadingIcon: Icon(
              c.id == campaign?.id ? Icons.check : null,
              size: 18,
            ),
            child: Text(c.name),
          ),
        if (campaigns.isNotEmpty) const Divider(height: 1),
        MenuItemButton(
          key: const Key('desktop-campaign-all'),
          onPressed: onAll,
          leadingIcon: const AppIcon(AppIcons.castle, size: 18),
          child: const Text('Todas las campañas'),
        ),
      ],
      builder: (context, controller, _) {
        void toggle() => controller.isOpen ? controller.close() : controller.open();
        final initial = Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: tokens.stoneRaised,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: tokens.rune),
          ),
          child: Text(
            campaign == null ? '?' : campaign!.name.characters.first.toUpperCase(),
            style: theme.textTheme.titleSmall?.copyWith(color: tokens.emberText),
          ),
        );
        return Tooltip(
          message: folded ? name : 'Cambiar de campaña',
          waitDuration: const Duration(milliseconds: 500),
          child: InkWell(
            key: const Key('desktop-campaign-picker'),
            borderRadius: BorderRadius.circular(8),
            onTap: toggle,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: folded
                  ? initial
                  : Row(
                      children: [
                        initial,
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            name,
                            key: const Key('desktop-campaign-name'),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: campaign == null ? tokens.boneMuted : tokens.bone,
                              height: 1.2,
                            ),
                          ),
                        ),
                        Icon(Icons.unfold_more, size: 18, color: tokens.boneMuted),
                      ],
                    ),
            ),
          ),
        );
      },
    );
  }
}

/// A place of the sidebar: a click opens it in the tab in front, Ctrl +
/// click or the middle button in a new one, the right button offers both.
class _SidebarItem extends StatefulWidget {
  const _SidebarItem({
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

  /// Whether the right button offers "Abrir en una pestaña nueva".
  final bool menu;

  @override
  State<_SidebarItem> createState() => _SidebarItemState();
}

class _SidebarItemState extends State<_SidebarItem> {
  final _menu = MenuController();

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final selected = widget.selected;
    final iconColor = selected ? tokens.emberText : tokens.boneMuted;
    final tile = Material(
      color: selected ? tokens.ember.withValues(alpha: 0.18) : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        key: widget.itemKey,
        borderRadius: BorderRadius.circular(8),
        onTap: () => widget.onOpen(_wantsNewTab()),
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
            child: const Text('Abrir aquí'),
          ),
          MenuItemButton(
            key: const Key('desktop-nav-new-tab'),
            onPressed: () => widget.onOpen(true),
            child: const Text('Abrir en una pestaña nueva'),
          ),
        ],
        child: item,
      ),
    );
  }
}
