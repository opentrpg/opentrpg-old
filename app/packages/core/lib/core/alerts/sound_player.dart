import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'alert_cue.dart';

abstract interface class SoundPlayer {
  Future<void> play(AlertCue cue, {double volume = 1});

  Future<bool> playFile(String path, {double volume = 1});
}

class SilentSoundPlayer implements SoundPlayer {
  const SilentSoundPlayer();

  @override
  Future<void> play(AlertCue cue, {double volume = 1}) async {}

  @override
  Future<bool> playFile(String path, {double volume = 1}) async => false;
}

final soundPlayerProvider = Provider<SoundPlayer>((ref) => const SilentSoundPlayer());
