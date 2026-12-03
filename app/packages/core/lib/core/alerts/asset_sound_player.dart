import 'dart:io';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/services.dart';

import 'alert_cue.dart';
import 'sound_player.dart';

class AssetSoundPlayer implements SoundPlayer {
  AssetSoundPlayer({AssetBundle? bundle, AudioPlayer Function()? player})
    : _bundle = bundle ?? rootBundle,
      _newPlayer = player ?? AudioPlayer.new;

  static String assetOf(AlertCue cue) => 'sounds/${cue.id}.opus';

  final AssetBundle _bundle;
  final AudioPlayer Function() _newPlayer;
  Set<String>? _assets;
  AudioPlayer? _player;

  Future<bool> has(AlertCue cue) async {
    _assets ??= (await AssetManifest.loadFromAssetBundle(_bundle)).listAssets().toSet();
    return _assets!.contains('assets/${assetOf(cue)}');
  }

  @override
  Future<void> play(AlertCue cue, {double volume = 1}) async {
    try {
      if (!await has(cue)) return;
      await _start(AssetSource(assetOf(cue)), volume);
    } catch (_) {
      return;
    }
  }

  @override
  Future<bool> playFile(String path, {double volume = 1}) async {
    try {
      if (!await File(path).exists()) return false;
      await _start(DeviceFileSource(path, mimeType: 'audio/ogg'), volume);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> _start(Source source, double volume) async {
    final player = _player ??= _newPlayer();
    await player.stop();
    await player.play(
      source,
      volume: volume,
      ctx: AudioContextConfig(
        focus: AudioContextConfigFocus.duckOthers,
        respectSilence: true,
      ).build(),
    );
  }
}
