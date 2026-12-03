import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/auth/user_dto.dart';
import '../../../l10n/core_l10n.dart';
import '../data/server_info_repository.dart';

class ProfileHeader extends StatelessWidget {
  const ProfileHeader(this.text, this.theme, {super.key});

  final String text;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Text(
      text,
      style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.primary),
    ),
  );
}

class ServerStatusTile extends ConsumerWidget {
  const ServerStatusTile({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final serverInfo = ref.watch(serverInfoProvider);
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
      child: serverInfo.when(
        loading: () => Row(
          children: [
            const SizedBox.square(dimension: 14, child: CircularProgressIndicator(strokeWidth: 2)),
            const SizedBox(width: 8),
            Text(l.profileServerChecking, style: theme.textTheme.bodySmall),
          ],
        ),
        data: (info) => Text(
          l.profileServerConnected(info.name, info.version),
          key: const Key('server-status'),
          style: theme.textTheme.bodySmall,
        ),
        error: (error, _) => Row(
          children: [
            Flexible(
              child: Text(
                l.profileServerUnreachable,
                key: const Key('server-status'),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
            ),
            TextButton.icon(
              onPressed: () => ref.invalidate(serverInfoProvider),
              icon: const Icon(Icons.refresh, size: 18),
              label: Text(l.profileServerRetry),
            ),
          ],
        ),
      ),
    );
  }
}

UserDto? currentUser(WidgetRef ref) {
  final auth = ref.watch(authControllerProvider);
  return auth is AuthSignedIn ? auth.user : null;
}
