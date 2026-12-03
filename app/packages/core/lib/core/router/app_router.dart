import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:go_router/go_router.dart';

import '../../features/campaigns/data/campaigns_controller.dart';
import '../../features/campaigns/domain/campaign_models.dart';
import '../auth/auth_controller.dart';
import '../auth/auth_state.dart';
import '../auth/session_end.dart';
import '../server/server_config_controller.dart';
import '../systems/game_system_ui.dart';
import '../systems/system_registry.dart';
import 'app_route_table.dart';
import 'app_routes.dart';
import 'route_redirects.dart';

export 'app_routes.dart';
export 'campaign_shell_routes.dart';
export 'route_redirects.dart';

final routerInitialLocationProvider = Provider<String>((ref) => AppRoutes.home);

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  void bump() => refresh.value++;
  ref.listen<AuthState>(authControllerProvider, (_, _) => bump());
  ref.listen<bool>(serverConfigProvider.select((config) => config.isConfigured), (_, _) => bump());
  ref.listen<Map<String, CampaignRole>>(campaignRoleCacheProvider, (_, _) => bump());

  final router = createAppRouter(
    read: ref.read,
    initialLocation: ref.read(routerInitialLocationProvider),
    refresh: refresh,
    systems: ref.watch(gameSystemsProvider),
  );

  ref.onDispose(() {
    router.dispose();
    refresh.dispose();
  });
  return router;
});

typedef ProviderRead = T Function<T>(ProviderListenable<T> provider);

final List<ProviderListenable<Object?>> appRouterRefreshProviders = [
  authControllerProvider,
  serverConfigProvider.select((config) => config.isConfigured),
  campaignRoleCacheProvider,
];

GoRouter createAppRouter({
  required ProviderRead read,
  required String initialLocation,
  required Listenable refresh,
  required List<GameSystemUi> systems,
}) {
  bool hasServer() => read(serverConfigProvider).isConfigured;
  final rootNavigatorKey = GlobalKey<NavigatorState>();
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (context, state) {
      final location = state.uri.path;
      final auth = authRedirect(
        read(authControllerProvider),
        location,
        hasServer: hasServer(),
        returnTo: read(signInReturnProvider),
      );
      if (auth != null) return auth;
      final campaignId = campaignIdOf(location);
      if (campaignId == null) return null;
      return campaignModeRedirect(read(campaignRoleCacheProvider)[campaignId], location);
    },
    routes: appRouteTable(rootNavigatorKey, systems),
  );
}
