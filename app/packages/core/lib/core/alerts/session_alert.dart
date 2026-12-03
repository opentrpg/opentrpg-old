import 'package:flutter/foundation.dart';

import 'alert_cue.dart';
import 'alert_kind.dart';

@immutable
class SessionAlert {
  const SessionAlert({
    required this.kind,
    required this.key,
    this.title,
    this.campaignId,
    this.body = '',
    this.secret = false,
    this.screen,
    this.once = false,
  });

  final AlertKind kind;
  final String key;
  final String? title;
  final String? campaignId;
  final String body;
  final bool secret;
  final String? screen;
  final bool once;

  AlertCue? get cue => kind.cue;

  bool get quiet => kind.quiet;

  int get notificationId => key.hashCode & 0x7fffffff;
}
