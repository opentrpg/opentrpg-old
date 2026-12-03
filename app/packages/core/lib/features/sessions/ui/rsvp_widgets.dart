import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../../../l10n/core_l10n.dart';
import '../data/models.dart';

Color rsvpColor(BuildContext context, RsvpStatus status) => switch (status) {
  RsvpStatus.yes => context.tokens.mossText,
  RsvpStatus.no => Theme.of(context).colorScheme.error,
  RsvpStatus.maybe => context.tokens.arcaneText,
};

IconData rsvpIcon(RsvpStatus status) => switch (status) {
  RsvpStatus.yes => Icons.check_circle_outline,
  RsvpStatus.no => Icons.cancel_outlined,
  RsvpStatus.maybe => Icons.help_outline,
};

class RsvpCountChips extends StatelessWidget {
  const RsvpCountChips({super.key, required this.counts, this.showPending = false});

  final RsvpCounts counts;
  final bool showPending;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        for (final status in RsvpStatus.values)
          Chip(
            key: Key('count-${status.apiValue.toLowerCase()}'),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            avatar: Icon(rsvpIcon(status), size: 16, color: rsvpColor(context, status)),
            label: Text(strings.sessionsCountChip(status.label(strings), counts.of(status))),
          ),
        if (showPending)
          Chip(
            key: const Key('count-pending'),
            visualDensity: VisualDensity.compact,
            padding: EdgeInsets.zero,
            label: Text(strings.sessionsCountPending(counts.pending)),
          ),
      ],
    );
  }
}

class MyRsvpLabel extends StatelessWidget {
  const MyRsvpLabel({super.key, required this.rsvp, this.style});

  final RsvpStatus? rsvp;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final base = style ?? Theme.of(context).textTheme.bodySmall;
    if (rsvp == null) {
      return Text(
        strings.sessionsMyRsvpNone,
        style: base?.copyWith(color: scheme.onSurfaceVariant),
      );
    }
    return Text(
      strings.sessionsMyRsvp(rsvp!.label(strings)),
      style: base?.copyWith(color: rsvpColor(context, rsvp!), fontWeight: FontWeight.w600),
    );
  }
}
