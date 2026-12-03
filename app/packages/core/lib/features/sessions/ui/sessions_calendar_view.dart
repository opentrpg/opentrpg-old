import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../../core/ui/legacy_material_scope.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/domain/campaign_models.dart';
import '../data/models.dart';
import '../domain/sessions_format.dart';
import 'session_tile.dart';

class SessionsCalendarView extends StatelessWidget {
  const SessionsCalendarView({
    super.key,
    required this.campaign,
    required this.sessions,
    required this.focused,
    required this.selected,
    required this.onSelected,
    required this.onPageChanged,
  });

  final CampaignDetail campaign;
  final List<Session> sessions;
  final DateTime focused;
  final DateTime? selected;
  final void Function(DateTime selected, DateTime focused) onSelected;
  final ValueChanged<DateTime> onPageChanged;

  @override
  Widget build(BuildContext context) {
    ensureDateSymbols();
    final locale = Localizations.localeOf(context);
    final strings = context.l10n;
    final byDay = sessionsByDay(sessions);
    final selectedDay = selected;
    final daySessions = selectedDay == null ? const <Session>[] : byDay[dayOf(selectedDay)] ?? [];
    final theme = Theme.of(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.only(bottom: 88),
      children: [
        LegacyMaterialScope(
          child: TableCalendar<Session>(
            key: const Key('sessions-calendar'),
            locale: locale.languageCode,
            firstDay: DateTime.utc(2020),
            lastDay: DateTime.utc(2100),
            focusedDay: focused,
            startingDayOfWeek: StartingDayOfWeek.monday,
            calendarFormat: CalendarFormat.month,
            availableCalendarFormats: {CalendarFormat.month: strings.sessionsCalendarMonth},
            headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
            selectedDayPredicate: (day) => selectedDay != null && isSameDay(selectedDay, day),
            eventLoader: (day) => byDay[dayOf(day)] ?? const [],
            onDaySelected: onSelected,
            onPageChanged: onPageChanged,
          ),
        ),
        const Divider(),
        if (selectedDay == null)
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              strings.sessionsCalendarHint(timeZoneLabel(campaign.timeZoneId)),
              style: theme.textTheme.bodyMedium,
            ),
          )
        else if (daySessions.isEmpty)
          Padding(
            key: const Key('sessions-day-empty'),
            padding: const EdgeInsets.all(16),
            child: Text(
              strings.sessionsDayEmpty(formatDate(selectedDay, locale)),
              style: theme.textTheme.bodyMedium,
            ),
          )
        else
          for (final s in daySessions) SessionTile(campaignId: campaign.id, session: s),
      ],
    );
  }
}
