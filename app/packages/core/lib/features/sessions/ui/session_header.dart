import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../data/models.dart';
import '../domain/sessions_format.dart';
import 'session_widgets.dart';

class SessionHeader extends StatelessWidget {
  const SessionHeader({super.key, required this.session});

  final Session session;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final s = session;
    final offset = zoneOffsetLabel(s.timeZoneId, s.localStart);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                s.title,
                key: const Key('session-title'),
                style: theme.textTheme.headlineSmall,
              ),
            ),
            SessionStatusBadge(status: s.status),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            const Icon(Icons.schedule, size: 18),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                formatLongDateTime(s.localStart, Localizations.localeOf(context)),
                key: const Key('session-when'),
              ),
            ),
          ],
        ),
        Padding(
          padding: const EdgeInsets.only(left: 24, top: 2),
          child: Text(
            '${strings.sessionsTimeZone(timeZoneName(s.timeZoneId))}${offset == null ? '' : ' ($offset)'}'
            '${s.durationMinutes == null ? '' : ' · ${strings.sessionsDuration(formatMinutes(s.durationMinutes!, strings))}'}',
            style: theme.textTheme.bodySmall,
          ),
        ),
        if (s.location != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              const Icon(Icons.place_outlined, size: 18),
              const SizedBox(width: 6),
              Expanded(child: Text(s.location!, key: const Key('session-location'))),
            ],
          ),
        ],
      ],
    );
  }
}
