import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/motion/wax_seal.dart';
import '../../../../core/ui/markdown_view.dart';
import '../../../../l10n/core_l10n.dart';
import '../../../sessions/domain/session_dates.dart';
import '../../data/models.dart';
import '../../data/session_controllers.dart';
import '../session_feedback.dart';

Future<void> openDirectMessage(
  BuildContext context,
  WidgetRef ref,
  String campaignId,
  DirectMessage message,
) async {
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
                directMessageFrom(strings, message, Localizations.localeOf(dialogContext)),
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

String directMessageFrom(CoreLocalizations strings, DirectMessage m, Locale locale) {
  final date = m.sentAt == null ? null : formatNumericDateTime(m.sentAt!.toLocal(), locale);
  return [
    if (m.senderDisplayName.isNotEmpty) strings.sessionInboxFrom(m.senderDisplayName),
    ?date,
  ].join(' · ');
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
