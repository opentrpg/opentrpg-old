import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final appResumedAfterBackgroundProvider = Provider<Stream<void>>((ref) => const Stream.empty());

class AppResumeWatcher {
  AppResumeWatcher({this.threshold = const Duration(seconds: 30), DateTime Function()? clock})
    : _clock = clock ?? DateTime.now;

  final Duration threshold;
  final DateTime Function() _clock;
  final _resumed = StreamController<void>.broadcast();
  DateTime? _hiddenAt;
  AppLifecycleListener? _listener;

  Stream<void> get resumedAfterBackground => _resumed.stream;

  void attach() {
    _listener ??= AppLifecycleListener(onHide: onHidden, onResume: onResumed);
  }

  void onHidden() => _hiddenAt ??= _clock();

  void onResumed() {
    final hiddenAt = _hiddenAt;
    _hiddenAt = null;
    if (hiddenAt != null && _clock().difference(hiddenAt) > threshold) _resumed.add(null);
  }

  void dispose() {
    _listener?.dispose();
    _listener = null;
    unawaited(_resumed.close());
  }
}
