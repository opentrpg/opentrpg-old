import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/cache/cache_maintenance.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/server/server_config_controller.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/style_background.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/update/update_settings_tiles.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../../dice/three_d/dice_settings_tiles.dart';
import '../../../l10n/core_l10n.dart';
import 'edit_name_dialog.dart';
import 'profile_parts.dart';

export 'profile_parts.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _editName(BuildContext context, WidgetRef ref, String current) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => EditNameDialog(initialName: current),
    );
    if (name == null || name == current || !context.mounted) return;
    final l = context.l10n;
    await runAction(
      context,
      () => ref.read(authControllerProvider.notifier).updateProfile(displayName: name),
      success: l.profileNameUpdated,
      errors: {400: l.profileNameInvalid},
      describe: describeApiError,
    );
  }

  Future<void> _toggleNotifications(BuildContext context, WidgetRef ref, bool enabled) => runAction(
    context,
    () => ref.read(authControllerProvider.notifier).updateProfile(notificationsEnabled: enabled),
    success: enabled ? context.l10n.profileNotificationsOn : context.l10n.profileNotificationsOff,
    describe: describeApiError,
  );

  Future<void> _clearCache(BuildContext context, WidgetRef ref) async {
    final l = context.l10n;
    final confirmed = await confirmAction(
      context,
      title: l.profileClearCacheTitle,
      message: l.profileClearCacheMessage,
      confirmLabel: l.profileClearCacheConfirm,
    );
    if (!confirmed || !context.mounted) return;
    await ref.read(cacheMaintenanceProvider).clearAll();
    if (!context.mounted) return;
    showAppMessage(context, l.profileCacheCleared);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final auth = ref.watch(authControllerProvider);
    final user = auth is AuthSignedIn ? auth.user : null;
    final theme = Theme.of(context);
    final l = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l.profileTitle)),
      body: StyleBackground(
        child: user == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                key: const Key('profile-list'),
                padding: const EdgeInsets.only(bottom: 24),
                children: [
                  ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.person_outline)),
                    title: Text(user.displayName, key: const Key('home-greeting')),
                    subtitle: Text(
                      '${user.email} · ${user.role.label}',
                      key: const Key('home-role'),
                    ),
                  ),
                  ProfileHeader(l.profileSectionAccount, theme),
                  ListTile(
                    key: const Key('home-edit-name'),
                    leading: const Icon(Icons.edit_outlined),
                    title: Text(l.profileEditName),
                    onTap: () => _editName(context, ref, user.displayName),
                  ),
                  SwitchListTile(
                    key: const Key('home-notifications'),
                    secondary: const Icon(Icons.mail_outline),
                    title: Text(l.profileNotifications),
                    subtitle: Text(l.profileNotificationsSubtitle),
                    value: user.notificationsEnabled,
                    onChanged: (value) => _toggleNotifications(context, ref, value),
                  ),
                  ProfileHeader(l.profileSectionApp, theme),
                  ListTile(
                    key: const Key('home-appearance'),
                    leading: const Icon(Icons.palette_outlined),
                    title: Text(l.profileAppearance),
                    subtitle: Text(l.profileAppearanceSubtitle),
                    onTap: () => context.push(AppRoutes.appearance),
                  ),
                  ListTile(
                    key: const Key('home-alerts'),
                    leading: const AppIcon(AppIcons.bell),
                    title: Text(l.alertSettingsTitle),
                    subtitle: Text(l.alertSettingsSubtitle),
                    onTap: () => context.push(AppRoutes.alertSettings),
                  ),
                  const DiceSettingsTiles(),
                  const UpdateSettingsTiles(),
                  ListTile(
                    key: const Key('home-clear-cache'),
                    leading: const Icon(Icons.cleaning_services_outlined),
                    title: Text(l.profileClearCacheTitle),
                    onTap: () => _clearCache(context, ref),
                  ),
                  ListTile(
                    key: const Key('home-server'),
                    leading: const Icon(Icons.dns_outlined),
                    title: Text(l.profileServer),
                    subtitle: Text(ref.watch(serverConfigProvider).baseUrl),
                    onTap: () => context.push(AppRoutes.server),
                  ),
                  const ServerStatusTile(),
                  if (user.isAdmin) ...[
                    ProfileHeader(l.profileSectionAdmin, theme),
                    ListTile(
                      key: const Key('home-admin-users'),
                      leading: const Icon(Icons.manage_accounts_outlined),
                      title: Text(l.profileAdminUsers),
                      onTap: () => context.push(AppRoutes.adminUsers),
                    ),
                    ListTile(
                      key: const Key('home-admin-content'),
                      leading: const Icon(Icons.inventory_2_outlined),
                      title: Text(l.profileAdminContent),
                      subtitle: Text(l.profileAdminContentSubtitle),
                      onTap: () => context.push(AppRoutes.adminContent),
                    ),
                  ],
                  ProfileHeader(l.profileSectionAbout, theme),
                  ListTile(
                    key: const Key('home-attribution'),
                    leading: const Icon(Icons.info_outline),
                    title: Text(l.profileAttributions),
                    onTap: () => context.push(AppRoutes.attributions),
                  ),
                  const Divider(),
                  ListTile(
                    key: const Key('home-logout'),
                    leading: Icon(Icons.logout, color: theme.colorScheme.error),
                    title: Text(l.profileLogout, style: TextStyle(color: theme.colorScheme.error)),
                    onTap: () => ref.read(authControllerProvider.notifier).logout(),
                  ),
                ],
              ),
      ),
    );
  }
}
