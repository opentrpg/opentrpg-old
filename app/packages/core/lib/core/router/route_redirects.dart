import '../../features/campaigns/domain/campaign_models.dart';
import '../auth/auth_state.dart';
import '../auth/session_end.dart';
import 'app_routes.dart';

String? authRedirect(
  AuthState auth,
  String location, {
  bool hasServer = true,
  SignInReturn? returnTo,
}) {
  if (!hasServer) return location == AppRoutes.server ? null : AppRoutes.server;
  if (location == AppRoutes.server) return null;
  switch (auth) {
    case AuthUnknown():
      return location == AppRoutes.splash ? null : AppRoutes.splash;
    case AuthSignedOut():
      const open = {AppRoutes.login, AppRoutes.forgotPassword};
      return open.contains(location) ? null : AppRoutes.login;
    case AuthSignedIn(:final user):
      const guestOnly = {AppRoutes.splash, AppRoutes.login, AppRoutes.forgotPassword};
      if (guestOnly.contains(location)) {
        final back = returnTo?.userId == user.id ? returnTo?.location : null;
        return back ?? AppRoutes.home;
      }
      if (location.startsWith('/admin') && !user.isAdmin) return AppRoutes.home;
      return null;
  }
}

String? campaignIdOf(String location) {
  final segments = Uri.parse(location).pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length < 2 || segments.first != 'campaigns') return null;
  return segments[1];
}

String? campaignModeRedirect(CampaignRole? role, String location) {
  final segments = Uri.parse(location).pathSegments.where((s) => s.isNotEmpty).toList();
  if (segments.length < 2 || segments.first != 'campaigns') return null;
  final id = segments[1];
  final roleView = switch (role) {
    null => AppRoutes.campaignGeneralView(id),
    CampaignRole.player => AppRoutes.campaignPlayerView(id),
    _ => AppRoutes.campaignDmView(id),
  };
  if (segments.length == 2) return roleView;
  if (role == null) return null;
  return switch (segments[2]) {
    'dm' when !role.isAtLeastDm => roleView,
    'player' when role != CampaignRole.player => roleView,
    _ => null,
  };
}
