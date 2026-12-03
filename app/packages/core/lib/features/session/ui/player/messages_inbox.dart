import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/motion/wax_seal.dart';
import '../../../../core/systems/system_terms_ref.dart';
import '../../../../core/theme/app_icon.dart';
import '../../../../core/theme/components.dart';
import '../../../../core/theme/icons.dart';
import '../../../../core/theme/reserved_gold.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/ui/markdown_view.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../sessions/domain/session_dates.dart';
import '../../data/models.dart';
import '../../data/session_controllers.dart';
import '../session_feedback.dart';

class MessagesInbox extends ConsumerWidget {
  const MessagesInbox({super.key, required this.campaignId});

  final String campaignId;

  Future<void> _open(BuildContext context, WidgetRef ref, DirectMessage message) async {
    final strings = context.l10n;
    final sealed = !message.isRead;
    if (sealed) {
      runTableAction(
        context,
        () => ref.read(messagesControllerProvider(campaignId).notifier).markRead(message.id),
      );
    }
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.sessionInboxTo(message.characterName)),
        content: SizedBox(
          width: double.maxFinite,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (sealed) const Center(child: _BreakingSeal()),
                Text(
                  _from(strings, message, Localizations.localeOf(dialogContext)),
                  style: Theme.of(dialogContext).textTheme.bodySmall,
                ),
                const SizedBox(height: 8),
                MarkdownView(
                  key: const Key('message-body-view'),
                  data: message.body,
                  selectable: true,
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            key: const Key('message-close'),
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: Text(strings.sessionInboxClose),
          ),
        ],
      ),
    );
  }

  static String _from(CoreLocalizations strings, DirectMessage m, Locale locale) {
    final date = m.sentAt == null ? null : formatNumericDateTime(m.sentAt!.toLocal(), locale);
    return [
      if (m.senderDisplayName.isNotEmpty) strings.sessionInboxFrom(m.senderDisplayName),
      ?date,
    ].join(' · ');
  }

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

    return ParchmentCard(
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
                              ? AppIcon(AppIcons.envelope, color: tokens.inkMuted)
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
                              _from(strings, m, Localizations.localeOf(context)),
                            ),
                          ),
                          onTap: () => _open(context, ref, m),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _BreakingSeal extends StatefulWidget {
  const _BreakingSeal();

  @override
  State<_BreakingSeal> createState() => _BreakingSealState();
}

class _BreakingSealState extends State<_BreakingSeal> {
  bool _broken = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) setState(() => _broken = true);
    });
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: SealBreak(key: const Key('message-seal'), broken: _broken, size: 48),
  );
}
