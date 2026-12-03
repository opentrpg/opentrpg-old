import 'package:material_ui/material_ui.dart';

import '../../../core/theme/reserved_gold.dart';
import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';

enum SessionEndedChoice { signIn, viewOffline }

Future<SessionEndedChoice?> showSessionEndedSheet(BuildContext context) =>
    showModalBottomSheet<SessionEndedChoice>(
      context: context,
      showDragHandle: true,
      useRootNavigator: true,
      builder: (_) => const SessionEndedSheet(),
    );

class SessionEndedSheet extends StatelessWidget {
  const SessionEndedSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final l10n = context.l10n;
    return SafeArea(
      child: Padding(
        key: const Key('session-ended-sheet'),
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                ReservedGold(
                  reason: GoldReason.pending,
                  child: Icon(Icons.schedule, color: tokens.oldGold),
                ),
                const SizedBox(width: 12),
                Expanded(child: Text(l10n.sessionEndedTitle, style: theme.textTheme.titleLarge)),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              l10n.sessionEndedBody,
              style: theme.textTheme.bodyLarge?.copyWith(color: tokens.boneMuted),
            ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('session-ended-sign-in'),
              onPressed: () => Navigator.of(context).pop(SessionEndedChoice.signIn),
              child: Text(l10n.sessionEndedSignIn),
            ),
            const SizedBox(height: 8),
            TextButton(
              key: const Key('session-ended-view-offline'),
              onPressed: () => Navigator.of(context).pop(SessionEndedChoice.viewOffline),
              child: Text(l10n.sessionEndedViewOffline),
            ),
          ],
        ),
      ),
    );
  }
}
