import 'package:material_ui/material_ui.dart';

import '../../../core/auth/user_dto.dart';
import '../../../l10n/core_l10n.dart';

enum AdminUserAction { resendSetup, toggleActive, changeRole }

class AdminUserTile extends StatelessWidget {
  const AdminUserTile({
    super.key,
    required this.user,
    required this.isSelf,
    required this.onAction,
  });

  final UserDto user;
  final bool isSelf;
  final ValueChanged<AdminUserAction> onAction;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final details = [
      user.role.label,
      if (!user.isActive) strings.adminUsersInactive,
      if (!user.hasPassword) strings.adminUsersPendingSetup,
    ].join(' · ');

    return ListTile(
      key: Key('user-${user.id}'),
      leading: CircleAvatar(
        child: Text(user.displayName.isEmpty ? '?' : user.displayName[0].toUpperCase()),
      ),
      title: Text(
        user.displayName,
        style: user.isActive ? null : const TextStyle(decoration: TextDecoration.lineThrough),
      ),
      subtitle: Text('${user.email}\n$details'),
      isThreeLine: true,
      trailing: PopupMenuButton<AdminUserAction>(
        key: Key('user-menu-${user.id}'),
        onSelected: onAction,
        itemBuilder: (_) => [
          PopupMenuItem(
            value: AdminUserAction.resendSetup,
            child: Text(strings.adminUsersResendSetup),
          ),
          PopupMenuItem(
            value: AdminUserAction.toggleActive,
            enabled: !isSelf,
            child: Text(user.isActive ? strings.adminUsersDeactivate : strings.adminUsersActivate),
          ),
          PopupMenuItem(
            value: AdminUserAction.changeRole,
            enabled: !isSelf,
            child: Text(strings.adminUsersChangeRole),
          ),
        ],
      ),
    );
  }
}
