import 'package:material_ui/material_ui.dart';

import '../../../core/theme/components.dart' show controlTextStyle;
import '../../../l10n/core_l10n.dart';
import '../domain/sessions_format.dart';
import 'offset_unit.dart';

typedef CalendarSettings = ({String timeZoneId, List<int> reminderOffsetsMinutes});

const _maxOffsets = 10;
const _maxOffsetMinutes = 43200;

class CalendarSettingsDialog extends StatefulWidget {
  const CalendarSettingsDialog({
    super.key,
    required this.initialTimeZoneId,
    required this.initialOffsets,
  });

  final String initialTimeZoneId;
  final List<int> initialOffsets;

  @override
  State<CalendarSettingsDialog> createState() => _CalendarSettingsDialogState();
}

class _CalendarSettingsDialogState extends State<CalendarSettingsDialog> {
  late String _zone;
  late List<int> _offsets;
  final _customZone = TextEditingController();
  final _amount = TextEditingController();
  OffsetUnit _unit = OffsetUnit.hours;
  String? _zoneError;
  String? _offsetError;

  List<String> get _zones => [
    if (!commonTimeZones.contains(widget.initialTimeZoneId)) widget.initialTimeZoneId,
    ...commonTimeZones,
  ];

  @override
  void initState() {
    super.initState();
    _zone = widget.initialTimeZoneId;
    _offsets = [...widget.initialOffsets]..sort((a, b) => b.compareTo(a));
  }

  @override
  void dispose() {
    _customZone.dispose();
    _amount.dispose();
    super.dispose();
  }

  void _addOffset() {
    final strings = context.l10n;
    final amount = int.tryParse(_amount.text.trim());
    if (amount == null || amount < 1) {
      setState(() => _offsetError = strings.sessionsOffsetInvalid);
      return;
    }
    final minutes = amount * _unit.factor;
    String? error;
    if (minutes > _maxOffsetMinutes) {
      error = strings.sessionsOffsetMax;
    } else if (_offsets.contains(minutes)) {
      error = strings.sessionsOffsetDuplicate;
    } else if (_offsets.length >= _maxOffsets) {
      error = strings.sessionsOffsetLimit(_maxOffsets);
    }
    setState(() {
      _offsetError = error;
      if (error == null) {
        _offsets = [..._offsets, minutes]..sort((a, b) => b.compareTo(a));
        _amount.clear();
      }
    });
  }

  void _save() {
    final strings = context.l10n;
    final custom = _customZone.text.trim();
    final zone = custom.isEmpty ? _zone : custom;
    if (!isKnownTimeZone(zone)) {
      setState(() => _zoneError = strings.sessionsZoneInvalid);
      return;
    }
    Navigator.of(context).pop((timeZoneId: zone, reminderOffsetsMinutes: _offsets));
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final theme = Theme.of(context);
    return AlertDialog(
      title: Text(strings.sessionsSettingsTitle),
      content: SizedBox(
        width: double.maxFinite,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              DropdownButtonFormField<String>(
                style: controlTextStyle(context),
                key: const Key('settings-zone'),
                initialValue: _zone,
                isExpanded: true,
                decoration: InputDecoration(labelText: strings.sessionsSettingsZone),
                items: [for (final z in _zones) DropdownMenuItem(value: z, child: Text(timeZoneLabel(z)))],
                onChanged: (value) => setState(() {
                  _zone = value ?? _zone;
                  _zoneError = null;
                }),
              ),
              TextField(
                key: const Key('settings-zone-custom'),
                controller: _customZone,
                decoration: InputDecoration(
                  labelText: strings.sessionsZoneCustom,
                  hintText: strings.sessionsZoneCustomHint,
                  errorText: _zoneError,
                ),
                onChanged: (_) => setState(() => _zoneError = null),
              ),
              const SizedBox(height: 20),
              Text(strings.sessionsReminders, style: theme.textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(strings.sessionsRemindersHint, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
              if (_offsets.isEmpty)
                Text(strings.sessionsNoOffsets, key: const Key('settings-no-offsets'))
              else
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    for (final minutes in _offsets)
                      InputChip(
                        key: Key('settings-offset-$minutes'),
                        label: Text(formatOffsetBefore(minutes, strings)),
                        onDeleted: () => setState(() => _offsets = [..._offsets]..remove(minutes)),
                      ),
                  ],
                ),
              const SizedBox(height: 8),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 80,
                    child: TextField(
                      key: const Key('settings-offset-amount'),
                      controller: _amount,
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        labelText: strings.sessionsOffsetBeforeLabel,
                        errorText: _offsetError,
                      ),
                      onSubmitted: (_) => _addOffset(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: OffsetUnitDropdown(
                      value: _unit,
                      onChanged: (value) => setState(() => _unit = value),
                    ),
                  ),
                  IconButton(
                    key: const Key('settings-offset-add'),
                    tooltip: strings.sessionsOffsetAdd,
                    onPressed: _addOffset,
                    icon: const Icon(Icons.add_circle_outline),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.sessionsDialogCancel),
        ),
        FilledButton(
          key: const Key('settings-save'),
          onPressed: _save,
          child: Text(strings.sessionsSave),
        ),
      ],
    );
  }
}
