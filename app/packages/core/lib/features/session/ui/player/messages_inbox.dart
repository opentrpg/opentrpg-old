import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/systems/system_terms_ref.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/reserved_gold.dart';
import '../../../../core/theme/textures.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../l10n/core_l10n.dart';
import '../../data/session_controllers.dart';
import '../session_feedback.dart';
import 'message_dialog.dart';

class MessagesInbox extends ConsumerWidget {
  const MessagesInbox({super.key, required this.campaignId});

  final String campaignId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final messages = ref.watch(messagesControllerProvider(campaignId));
    final gm = ref.watchGm(context, campaignId);
    final unread =
        ref.watch(unreadMessagesCountProvider(campaignId)).value ??
        (messages.value?.where((m) => !m.isRead).length ?? 0);

    return RuneCard(
      key: const Key('messages-inbox'),
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ReservedGold(
                reason: GoldReason.pending,
                child: Badge(
                  key: const Key('messages-unread-badge'),
                  isLabelVisible: unread > 0,
                  label: Text('$unread'),
                  child: AppIcon(
                    AppIcons.envelope,
                    color: unread > 0 ? tokens.oldGold : tokens.boneMuted,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(strings.sessionInboxTitle(gm), style: theme.textTheme.titleMedium),
              ),
            ],
          ),
          messages.when(
            skipLoadingOnReload: true,
            loading: () => const Padding(
              padding: EdgeInsets.all(12),
              child: Center(child: CircularProgressIndicator()),
            ),
            error: (error, _) => TextButton(
              onPressed: () => ref.invalidate(messagesControllerProvider(campaignId)),
              child: Text(strings.sessionInboxRetry(describeTableError(error))),
            ),
            data: (list) => list.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Text(strings.sessionInboxEmpty(gm), key: const Key('messages-empty')),
                  )
                : Column(
                    children: [
                      for (final m in list)
                        ListTile(
                          key: Key('message-${m.id}'),
                          contentPadding: EdgeInsets.zero,
                          leading: m.isRead
                              ? AppIcon(AppIcons.envelope, color: tokens.boneMuted)
                              : AppIcon(AppIcons.seal, color: tokens.blood),
                          title: Text(
                            m.body.split('\n').first,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: m.isRead ? null : const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            strings.sessionInboxItem(
                              m.characterName,
                              directMessageFrom(strings, m, Localizations.localeOf(context)),
                            ),
                          ),
                          onTap: () => openDirectMessage(context, ref, campaignId, m),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
