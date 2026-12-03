import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import '../domain/sessions_format.dart';

class SessionRemindersSection extends StatelessWidget {
  const SessionRemindersSection({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final reminders = session.reminders ?? const [];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(strings.sessionsReminders, style: theme.textTheme.titleMedium),
        const SizedBox(height: 4),
        if (reminders.isEmpty)
          Text(
            strings.sessionsRemindersEmpty,
            key: const Key('reminders-empty'),
            style: theme.textTheme.bodyMedium,
          ),
        for (final r in reminders)
          ListTile(
            key: Key('reminder-${r.offsetMinutes}'),
            dense: true,
            contentPadding: EdgeInsets.zero,
            leading: Icon(switch (r.state) {
              ReminderState.sent => Icons.mark_email_read_outlined,
              ReminderState.failed => Icons.error_outline,
              ReminderState.pending => Icons.schedule_send_outlined,
            }),
            title: Text(formatOffsetBefore(r.offsetMinutes, strings)),
            subtitle: Text(
              strings.sessionsReminderDelivery(
                formatShortDateTime(
                  utcToWallClock(session.timeZoneId, r.sendAt),
                  Localizations.localeOf(context),
                ),
              ),
            ),
            trailing: Text(
              r.state.label(strings),
              style: TextStyle(
                color: r.state == ReminderState.failed ? theme.colorScheme.error : null,
              ),
            ),
          ),
      ],
    );
  }
}
