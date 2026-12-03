import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/alert_cue.dart';
import 'package:opentrpg_core/core/alerts/asset_sound_player.dart';

class _ManifestBundle extends CachingAssetBundle {
  _ManifestBundle(this.assets);

  final List<String> assets;

  @override
  Future<ByteData> load(String key) async {
    if (key != 'AssetManifest.bin') throw StateError('missing $key');
    final manifest = {
      for (final asset in assets)
        asset: [
          {'asset': asset},
        ],
    };
    return const StandardMessageCodec().encodeMessage(manifest)!;
  }

  @override
  Future<String> loadString(String key, {bool cache = true}) async =>
      utf8.decode((await load(key)).buffer.asUint8List());
}

void main() {
  test('the cue files live under assets/sounds with their fixed ids', () {
    expect(AssetSoundPlayer.assetOf(AlertCue.levelUp), 'sounds/level-up.opus');
    expect(AssetSoundPlayer.assetOf(AlertCue.turn), 'sounds/turn.opus');
  });

  test('a cue without its file is silent and creates no player', () async {
    var players = 0;
    final player = AssetSoundPlayer(
      bundle: _ManifestBundle(['assets/sounds/rest.opus']),
      player: () => throw StateError('player ${++players}'),
    );

    await player.play(AlertCue.levelUp);

    expect(players, 0);
    expect(await player.has(AlertCue.rest), isTrue);
    expect(await player.has(AlertCue.message), isFalse);
  });

  test('a bundle without a manifest stays silent', () async {
    var players = 0;
    final player = AssetSoundPlayer(
      bundle: _ManifestBundle(const []),
      player: () => throw StateError('player ${++players}'),
    );

    await player.play(AlertCue.dice);

    expect(players, 0);
  });

  test('a missing pack file reports failure and creates no player', () async {
    var players = 0;
    final player = AssetSoundPlayer(
      bundle: _ManifestBundle(const []),
      player: () => throw StateError('player ${++players}'),
    );

    expect(await player.playFile('/no/such/pack/sound'), isFalse);
    expect(players, 0);
  });

  test('a pack file the player cannot open reports failure', () async {
    final directory = Directory.systemTemp.createTempSync('asset_player_test');
    addTearDown(() => directory.deleteSync(recursive: true));
    final file = File('${directory.path}/bad')..writeAsBytesSync(const [1, 2, 3]);
    final player = AssetSoundPlayer(
      bundle: _ManifestBundle(const []),
      player: () => throw StateError('cannot decode'),
    );

    expect(await player.playFile(file.path), isFalse);
  });
}
