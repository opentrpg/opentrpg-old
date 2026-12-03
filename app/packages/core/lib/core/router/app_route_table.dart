import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/home.dart';
import '../../features/admin/ui/admin_content_page.dart';
import '../../features/admin/ui/admin_users_page.dart';
import '../../features/auth/ui/forgot_password_page.dart';
import '../../features/auth/ui/login_page.dart';
import '../../features/auth/ui/splash_page.dart';
import '../../features/compendium/ui/compendium_page.dart';
import '../../features/dice/ui/dice_page.dart';
import '../../features/library/ui/library_page.dart';
import '../../features/server/ui/server_page.dart';
import '../../features/settings/ui/alert_permission_page.dart';
import '../../features/settings/ui/alert_settings_page.dart';
import '../../features/settings/ui/appearance_page.dart';
import '../systems/game_system_ui.dart';
import 'app_routes.dart';
import 'campaign_page_routes.dart';
import 'campaign_shell_routes.dart';

List<RouteBase> appRouteTable(
  GlobalKey<NavigatorState> rootNavigatorKey,
  List<GameSystemUi> systems,
) => [
  GoRoute(path: AppRoutes.server, builder: (context, state) => const ServerPage()),
  GoRoute(path: AppRoutes.splash, builder: (context, state) => const SplashPage()),
  GoRoute(path: AppRoutes.login, builder: (context, state) => const LoginPage()),
  GoRoute(path: AppRoutes.forgotPassword, builder: (context, state) => const ForgotPasswordPage()),
  StatefulShellRoute.indexedStack(
    builder: (context, state, navigationShell) => AppShell(navigationShell: navigationShell),
    branches: [
      StatefulShellBranch(
        routes: [GoRoute(path: AppRoutes.home, builder: (context, state) => const HomePage())],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(path: AppRoutes.compendium, builder: (context, state) => const CompendiumPage()),
        ],
      ),
      StatefulShellBranch(
        routes: [GoRoute(path: AppRoutes.dice, builder: (context, state) => const DicePage())],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(path: AppRoutes.library, builder: (context, state) => const LibraryPage()),
        ],
      ),
      StatefulShellBranch(
        routes: [
          GoRoute(path: AppRoutes.profile, builder: (context, state) => const ProfilePage()),
        ],
      ),
    ],
  ),
  GoRoute(path: AppRoutes.adminUsers, builder: (context, state) => const AdminUsersPage()),
  GoRoute(path: AppRoutes.adminContent, builder: (context, state) => const AdminContentPage()),
  GoRoute(path: AppRoutes.attributions, builder: (context, state) => const AttributionPage()),
  GoRoute(path: AppRoutes.appearance, builder: (context, state) => const AppearancePage()),
  GoRoute(path: AppRoutes.alertSettings, builder: (context, state) => const AlertSettingsPage()),
  GoRoute(
    path: AppRoutes.alertPermission,
    builder: (context, state) => const AlertPermissionPage(),
  ),
  ...campaignShellRoutes(rootNavigatorKey),
  ...campaignPageRoutes,
  for (final system in systems) ...system.routes(rootNavigatorKey),
];
