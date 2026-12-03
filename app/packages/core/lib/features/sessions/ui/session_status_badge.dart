import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';
import '../data/models.dart';
import '../domain/sessions_format.dart';

class SessionStatusBadge extends StatelessWidget {
  const SessionStatusBadge({super.key, required this.status});

  final SessionStatus status;

  @override
  Widget build(BuildContext context) {
    if (status == SessionStatus.scheduled) return const SizedBox.shrink();
    final scheme = Theme.of(context).colorScheme;
    final tokens = context.tokens;
    final cancelled = status == SessionStatus.cancelled;
    return Container(
      key: Key('session-status-${status.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: cancelled ? scheme.errorContainer : tokens.stoneRaised,
        borderRadius: BorderRadius.circular(12),
        border: cancelled ? null : Border.all(color: tokens.rune),
      ),
      child: Text(
        status.label(context.l10n),
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(color: cancelled ? scheme.onErrorContainer : tokens.boneMuted),
      ),
    );
  }
}

String sessionHeading(int number, String title, [CoreLocalizations? l10n]) {
  final strings = l10n ?? lookupCoreLocalizations(deviceLocale());
  return number > 0 ? strings.sessionsHeading(number, title) : title;
}

String sessionWhen(Session s, [Locale? locale]) => formatShortDateTime(s.localStart, locale);
