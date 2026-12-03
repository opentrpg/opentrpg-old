import 'session_enums.dart';

class SessionDraft {
  const SessionDraft({
    required this.title,
    required this.startsAt,
    this.durationMinutes,
    this.location,
    this.notes,
  });

  final String title;
  final DateTime startsAt;
  final int? durationMinutes;
  final String? location;
  final String? notes;

  Map<String, dynamic> toJson() => {
    'title': title,
    'startsAt': startsAt.toUtc().toIso8601String(),
    'durationMinutes': ?durationMinutes,
    if (location != null && location!.trim().isNotEmpty) 'location': location!.trim(),
    if (notes != null && notes!.trim().isNotEmpty) 'notes': notes,
  };
}

class Clearable<T> {
  const Clearable(this.value);

  final T? value;
}

class SessionPatch {
  const SessionPatch({
    this.title,
    this.startsAt,
    this.status,
    this.durationMinutes,
    this.location,
    this.notes,
  });

  final String? title;
  final DateTime? startsAt;
  final SessionStatus? status;
  final Clearable<int>? durationMinutes;
  final Clearable<String>? location;
  final Clearable<String>? notes;

  bool get isEmpty =>
      title == null &&
      startsAt == null &&
      status == null &&
      durationMinutes == null &&
      location == null &&
      notes == null;

  Map<String, dynamic> toJson() => {
    'title': ?title,
    if (startsAt != null) 'startsAt': startsAt!.toUtc().toIso8601String(),
    if (status != null) 'status': status!.apiValue,
    if (durationMinutes != null) 'durationMinutes': durationMinutes!.value,
    if (location != null) 'location': location!.value,
    if (notes != null) 'notes': notes!.value,
  };
}
