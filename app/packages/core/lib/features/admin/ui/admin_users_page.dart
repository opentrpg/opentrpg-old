import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/auth/user_dto.dart';
import '../../../core/network/connectivity.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/ui/infinite_scroll_list.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../data/admin_users_controller.dart';
import 'admin_user_tile.dart';
import 'admin_users_actions.dart';

class AdminUsersPage extends ConsumerStatefulWidget {
  const AdminUsersPage({super.key});

  @override
  ConsumerState<AdminUsersPage> createState() => _AdminUsersPageState();
}

class _AdminUsersPageState extends ConsumerState<AdminUsersPage> with AdminUsersActions {
  final _searchController = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), () => usersController.search(value));
  }

  Future<void> _onAction(AdminUserAction action, UserDto user) async {
    final strings = context.l10n;
    switch (action) {
      case AdminUserAction.resendSetup:
        await run(
          () => usersController.resendSetupEmail(user.id),
          success: strings.adminUsersSetupResent(user.email),
        );
      case AdminUserAction.toggleActive:
        await run(
          () => usersController.updateUser(user.id, isActive: !user.isActive),
          success: user.isActive ? strings.adminUsersDeactivated : strings.adminUsersActivated,
          errors: {400: strings.adminUsersErrorSelfDeactivate},
        );
      case AdminUserAction.changeRole:
        final role = await showDialog<UserRole>(
          context: context,
          builder: (_) => SimpleDialog(
            title: Text(strings.adminUsersRoleDialogTitle(user.displayName)),
            children: [
              for (final r in UserRole.values)
                SimpleDialogOption(
                  onPressed: () => Navigator.of(context).pop(r),
                  child: Row(
                    children: [
                      Icon(r == user.role ? Icons.radio_button_checked : Icons.radio_button_off),
                      const SizedBox(width: 12),
                      Text(r.label),
                    ],
                  ),
                ),
            ],
          ),
        );
        if (role == null || role == user.role) return;
        await run(
          () => usersController.updateUser(user.id, role: role),
          success: strings.adminUsersRoleUpdated,
          errors: {400: strings.adminUsersErrorSelfDemote},
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final users = ref.watch(adminUsersControllerProvider);
    final auth = ref.watch(authControllerProvider);
    final currentUserId = auth is AuthSignedIn ? auth.user.id : null;
    final canWrite = ref.watch(canWriteProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.adminUsersTitle),
        actions: [
          IconButton(
            key: const Key('admin-export-users'),
            icon: const Icon(Icons.file_download_outlined),
            tooltip: canWrite ? context.l10n.adminUsersExportTooltip : needsConnectionMessage,
            onPressed: canWrite ? exportUsers : null,
          ),
          IconButton(
            key: const Key('admin-import-users'),
            icon: const Icon(Icons.file_upload_outlined),
            tooltip: canWrite ? context.l10n.adminUsersImportTooltip : needsConnectionMessage,
            onPressed: canWrite ? importUsers : null,
          ),
          IconButton(
            key: const Key('admin-content'),
            icon: const Icon(Icons.inventory_2_outlined),
            tooltip: context.l10n.adminUsersContentTooltip,
            onPressed: () => context.push(AppRoutes.adminContent),
          ),
        ],
      ),
      floatingActionButton: OfflineAwareFab(
        fabKey: const Key('admin-new-user'),
        onPressed: createUser,
        icon: const Icon(Icons.person_add_alt_1),
        label: Text(context.l10n.adminUsersNewUser),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: TextField(
              key: const Key('admin-search'),
              controller: _searchController,
              onChanged: _onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: context.l10n.adminUsersSearchHint,
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(
            child: users.when(
              skipLoadingOnReload: true,
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(describeApiError(error), textAlign: TextAlign.center),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => ref.invalidate(adminUsersControllerProvider),
                      icon: const Icon(Icons.refresh),
                      label: Text(context.l10n.adminUsersRetry),
                    ),
                  ],
                ),
              ),
              data: (page) {
                if (page.items.isEmpty) {
                  return Center(child: Text(context.l10n.adminUsersEmpty));
                }
                return InfiniteScrollList(
                  listKey: const Key('admin-users-list'),
                  padding: const EdgeInsets.only(bottom: 88),
                  itemCount: page.items.length,
                  hasMore: page.hasMore,
                  onLoadMore: usersController.loadMore,
                  itemBuilder: (context, i) {
                    final user = page.items[i];
                    return AdminUserTile(
                      user: user,
                      isSelf: user.id == currentUserId,
                      onAction: (action) => _onAction(action, user),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
