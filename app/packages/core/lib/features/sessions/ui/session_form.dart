import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/ui/app_message.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/ui/feedback.dart';
import '../data/models.dart';
import '../data/sessions_controllers.dart';
import '../domain/sessions_format.dart';
import 'session_form_fields.dart';
import 'session_form_preview.dart';
import 'session_widgets.dart';

class SessionForm extends ConsumerStatefulWidget {
  const SessionForm({super.key, required this.campaignId, required this.timeZoneId, this.session});

  final String campaignId;
  final String timeZoneId;
  final Session? session;

  @override
  ConsumerState<SessionForm> createState() => _SessionFormState();
}

class _SessionFormState extends ConsumerState<SessionForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _duration;
  late final TextEditingController _location;
  late final TextEditingController _notes;
  DateTime? _date;
  TimeOfDay? _time;
  bool _dateMissing = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final s = widget.session;
    _title = TextEditingController(text: s?.title ?? '');
    _duration = TextEditingController(text: s?.durationMinutes?.toString() ?? '');
    _location = TextEditingController(text: s?.location ?? '');
    _notes = TextEditingController(text: s?.notes ?? '');
    if (s != null) {
      final local = s.localStart;
      _date = DateTime(local.year, local.month, local.day);
      _time = TimeOfDay(hour: local.hour, minute: local.minute);
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _duration.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  DateTime? get _wallClock => _date == null || _time == null
      ? null
      : DateTime(_date!.year, _date!.month, _date!.day, _time!.hour, _time!.minute);

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: context.l10n.sessionsPickDateHelp,
    );
    if (picked != null) setState(() => _date = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 20, minute: 0),
      helpText: context.l10n.sessionsPickTimeHelp(widget.timeZoneId),
    );
    if (picked != null) setState(() => _time = picked);
  }

  Future<void> _save() async {
    final strings = context.l10n;
    final valid = _formKey.currentState!.validate();
    final wall = _wallClock;
    setState(() => _dateMissing = wall == null);
    if (!valid || wall == null) return;

    final startsAt = zonedToUtc(widget.timeZoneId, wall);
    if (startsAt == null) {
      showAppMessage(context, strings.sessionsZoneUnknown(widget.timeZoneId));
      return;
    }
    final duration = int.tryParse(_duration.text.trim());
    final location = _location.text.trim();
    final notes = _notes.text.trim();
    final original = widget.session;
    final router = GoRouter.of(context);
    setState(() => _saving = true);

    final bool done;
    if (original == null) {
      final draft = SessionDraft(
        title: _title.text.trim(),
        startsAt: startsAt,
        durationMinutes: duration,
        location: location,
        notes: notes.isEmpty ? null : _notes.text,
      );
      done = await runAction(
        context,
        () async {
          await ref.read(sessionsControllerProvider(widget.campaignId).notifier).create(draft);
        },
        success: strings.sessionsScheduled,
        describe: describeSessionError,
      );
    } else {
      final patch = SessionPatch(
        title: _title.text.trim() == original.title ? null : _title.text.trim(),
        startsAt: startsAt.isAtSameMomentAs(original.startsAt) ? null : startsAt,
        durationMinutes: duration == original.durationMinutes ? null : Clearable(duration),
        location: location == (original.location ?? '')
            ? null
            : Clearable(location.isEmpty ? null : location),
        notes: notes == (original.notes?.trim() ?? '')
            ? null
            : Clearable(notes.isEmpty ? null : _notes.text),
      );
      if (patch.isEmpty) {
        setState(() => _saving = false);
        if (router.canPop()) router.pop();
        return;
      }
      done = await runAction(
        context,
        () => ref.read(sessionControllerProvider(original.id).notifier).patch(patch),
        success: strings.sessionsSaved,
        describe: describeSessionError,
      );
    }
    if (!mounted) return;
    setState(() => _saving = false);
    if (done && router.canPop()) router.pop();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.l10n;
    final wall = _wallClock;
    final editing = widget.session != null;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(editing ? strings.sessionsEditTitle : strings.sessionsNew),
          actions: [
            OfflineAware(
              builder: (context, canWrite) => TextButton(
                key: const Key('session-save'),
                onPressed: _saving || !canWrite ? null : _save,
                child: Text(strings.sessionsSave),
              ),
            ),
          ],
          bottom: TabBar(
            tabs: [
              Tab(key: const Key('session-tab-edit'), text: strings.sessionsEdit),
              Tab(key: const Key('session-tab-preview'), text: strings.sessionsPreview),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SessionFormFields(
              formKey: _formKey,
              title: _title,
              duration: _duration,
              location: _location,
              notes: _notes,
              date: _date,
              wallClock: wall,
              time: _time,
              timeZoneId: widget.timeZoneId,
              dateMissing: _dateMissing,
              onPickDate: _pickDate,
              onPickTime: _pickTime,
            ),
            SessionFormPreview(title: _title, notes: _notes, wallClock: wall),
          ],
        ),
      ),
    );
  }
}
