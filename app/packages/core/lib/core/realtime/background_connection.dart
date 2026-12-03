import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

abstract interface class BackgroundConnection {
  Future<void> start(String campaignName);

  Future<void> stop();

  bool get isRunning;

  Stream<void> get disconnectRequests;
}

class NoopBackgroundConnection implements BackgroundConnection {
  const NoopBackgroundConnection();

  @override
  Future<void> start(String campaignName) async {}

  @override
  Future<void> stop() async {}

  @override
  bool get isRunning => false;

  @override
  Stream<void> get disconnectRequests => const Stream.empty();
}

final backgroundConnectionProvider = Provider<BackgroundConnection>(
  (ref) => const NoopBackgroundConnection(),
);

class RealtimeSuspension extends Notifier<bool> {
  @override
  bool build() {
    final listener = AppLifecycleListener(onResume: resume);
    ref.onDispose(listener.dispose);
    return false;
  }

  void suspend() => state = true;

  void resume() => state = false;
}

final realtimeSuspendedProvider = NotifierProvider<RealtimeSuspension, bool>(
  RealtimeSuspension.new,
);
