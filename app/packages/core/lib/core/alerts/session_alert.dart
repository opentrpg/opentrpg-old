import 'package:flutter/foundation.dart';

import 'alert_cue.dart';
import 'alert_kind.dart';

@immutable
class SessionAlert {
  const SessionAlert({
    required this.kind,
    required this.key,
    required this.title,
    this.campaignId,
    this.body = '',
    this.cue,
    this.secret = false,
    this.quiet = false,
  });

  final AlertKind kind;
  final String key;
  final String title;
  final String? campaignId;
  final String body;
  final AlertCue? cue;
  final bool secret;
  final bool quiet;

  int get notificationId => key.hashCode & 0x7fffffff;
}
