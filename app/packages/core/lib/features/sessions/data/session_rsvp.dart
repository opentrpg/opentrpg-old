import 'session_enums.dart';
import 'session_parsing.dart';

class SessionRsvp {
  const SessionRsvp({
    required this.userId,
    required this.displayName,
    required this.status,
    this.comment,
  });

  factory SessionRsvp.fromJson(Map<String, dynamic> json) => SessionRsvp(
    userId: json['userId'] as String,
    displayName: json['displayName'] as String? ?? '',
    status: RsvpStatus.fromApi(json['status'] as String?) ?? RsvpStatus.maybe,
    comment: nonEmptyText(json['comment']),
  );

  final String userId;
  final String displayName;
  final RsvpStatus status;
  final String? comment;
}

class RsvpCounts {
  const RsvpCounts({this.yes = 0, this.no = 0, this.maybe = 0, this.pending = 0});

  factory RsvpCounts.fromJson(Map<String, dynamic>? json) => RsvpCounts(
    yes: (json?['yes'] as num?)?.toInt() ?? 0,
    no: (json?['no'] as num?)?.toInt() ?? 0,
    maybe: (json?['maybe'] as num?)?.toInt() ?? 0,
    pending: (json?['pending'] as num?)?.toInt() ?? 0,
  );

  final int yes;
  final int no;
  final int maybe;
  final int pending;

  int of(RsvpStatus status) => switch (status) {
    RsvpStatus.yes => yes,
    RsvpStatus.no => no,
    RsvpStatus.maybe => maybe,
  };
}
