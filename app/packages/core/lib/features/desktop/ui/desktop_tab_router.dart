import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/systems/system_registry.dart';
import '../data/desktop_workspace.dart';

class DesktopTabRouter {
  DesktopTabRouter._(this.router, this.scope, this._refresh, this._subscriptions, this._listener);

  factory DesktopTabRouter.create(WidgetRef ref, DesktopTab tab, void Function(String) onMoved) {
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
      scheduleMicrotask(() => onMoved(location));
    }

    router.routerDelegate.addListener(listener);
    return DesktopTabRouter._(
      router,
      FocusScopeNode(debugLabel: 'tab ${tab.id}'),
      refresh,
      subscriptions,
      listener,
    );
  }

  final GoRouter router;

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
