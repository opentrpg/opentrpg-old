import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';
import '../domain/sessions_format.dart';

class SessionFormFields extends StatelessWidget {
  const SessionFormFields({
    super.key,
    required this.formKey,
    required this.title,
    required this.duration,
    required this.location,
    required this.notes,
    required this.date,
    required this.time,
    required this.wallClock,
    required this.timeZoneId,
    required this.dateMissing,
    required this.onPickDate,
    required this.onPickTime,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController title;
  final TextEditingController duration;
  final TextEditingController location;
  final TextEditingController notes;
  final DateTime? date;
  final TimeOfDay? time;
  final DateTime? wallClock;
  final String timeZoneId;
  final bool dateMissing;
  final VoidCallback onPickDate;
  final VoidCallback onPickTime;

  String? _validateDuration(CoreLocalizations strings, String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final n = int.tryParse(text);
    return n == null || n < 1 || n > 1440 ? strings.sessionsDurationRange : null;
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    final offset = zoneOffsetLabel(timeZoneId, wallClock ?? DateTime.now());
    final pickedTime = time;
    return Form(
      key: formKey,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextFormField(
            key: const Key('session-field-title'),
            controller: title,
            maxLength: 200,
            decoration: InputDecoration(labelText: strings.sessionsFieldTitle),
            validator: (v) => (v ?? '').trim().isEmpty ? strings.sessionsTitleRequired : null,
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('session-pick-date'),
                  onPressed: onPickDate,
                  icon: const Icon(Icons.calendar_today_outlined),
                  label: Text(
                    date == null
                        ? strings.sessionsPickDate
                        : formatDate(date!, Localizations.localeOf(context)),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('session-pick-time'),
                  onPressed: onPickTime,
                  icon: const Icon(Icons.schedule),
                  label: Text(
                    pickedTime == null
                        ? strings.sessionsPickTime
                        : '${pickedTime.hour.toString().padLeft(2, '0')}:'
                              '${pickedTime.minute.toString().padLeft(2, '0')}',
                  ),
                ),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              '${strings.sessionsCampaignZone(timeZoneName(timeZoneId))}${offset == null ? '' : ' ($offset)'}',
              key: const Key('session-zone'),
              style: theme.textTheme.bodySmall,
            ),
          ),
          if (dateMissing && wallClock == null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 4),
              child: Text(
                strings.sessionsDateRequired,
                key: const Key('session-date-error'),
                style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error),
              ),
            ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('session-field-duration'),
            controller: duration,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: strings.sessionsFieldDuration),
            validator: (v) => _validateDuration(strings, v),
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('session-field-location'),
            controller: location,
            maxLength: 200,
            decoration: InputDecoration(labelText: strings.sessionsFieldLocation),
          ),
          const SizedBox(height: 8),
          TextFormField(
            key: const Key('session-field-notes'),
            controller: notes,
            minLines: 5,
            maxLines: null,
            maxLength: 10000,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              labelText: strings.sessionsFieldNotes,
              alignLabelWithHint: true,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
    );
  }
}
