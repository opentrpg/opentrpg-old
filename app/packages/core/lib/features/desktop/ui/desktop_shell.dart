import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/router/app_router.dart';
import '../../../core/theme/tokens.dart';
import '../../activity/dm_feed_overlay.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../data/desktop_workspace.dart';
import 'desktop_sidebar.dart';
import 'desktop_tab_router.dart';
import 'desktop_tab_strip.dart';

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

class DesktopShell extends ConsumerStatefulWidget {
  const DesktopShell({super.key, required this.userId});

  final String userId;

  @override
  ConsumerState<DesktopShell> createState() => _DesktopShellState();
}

class _DesktopShellState extends ConsumerState<DesktopShell> implements DesktopTabsHost {
  final _routers = <String, DesktopTabRouter>{};
  final _focus = FocusNode(debugLabel: 'desktop-shell');
  String? _front;

  NotifierProvider<DesktopWorkspace, DesktopWorkspaceState> get _provider =>
      desktopWorkspaceProvider(widget.userId);

  DesktopWorkspace get _workspace => ref.read(_provider.notifier);

  DesktopTabRouter _routerOf(DesktopTab tab) => _routers.putIfAbsent(
    tab.id,
    () => DesktopTabRouter.create(ref, tab, (location) {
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

  void _sync(DesktopWorkspaceState state) {
    final open = {for (final tab in state.tabs) tab.id};
    for (final id in _routers.keys.where((id) => !open.contains(id)).toList()) {
      final closed = _routers.remove(id)!;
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
                  Positioned.fill(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DesktopSidebar(state: state, workspace: _workspace, host: this),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              DesktopTabStrip(state: state, workspace: _workspace),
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
                    ),
                  ),
                  if (state.campaignId case final campaignId?)
                    if (ref
                            .watch(campaignDetailControllerProvider(campaignId))
                            .value
                            ?.myRole
                            .isAtLeastDm ??
                        false)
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
