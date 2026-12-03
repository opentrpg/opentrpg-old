import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/files/file_disk_cache.dart';
import 'package:opentrpg_dnd5e/sounds/pack_sounds.dart';

class FakePackSoundsRepository implements PackSoundsRepository {
  List<PackSound> listed = const [];
  List<EventSound> events = const [];
  final Map<String, SoundDownload> served = {};
  final List<({String index, String? ifNoneMatch})> downloads = [];
  bool offline = false;

  @override
  Future<List<PackSound>> sounds(String campaignId) async => listed;

  @override
  Future<List<EventSound>> eventSounds(String campaignId) async => events;

  @override
  Future<SoundDownload> download(String index, {String? ifNoneMatch}) async {
    downloads.add((index: index, ifNoneMatch: ifNoneMatch));
    if (offline) throw const SocketException('offline');
    final served = this.served[index];
    if (served == null) throw StateError('404 $index');
    if (ifNoneMatch != null && ifNoneMatch == served.sha256) {
      return (sha256: served.sha256, bytes: null);
    }
    return served;
  }
}

PackSound packSound(String index, String sha) =>
    PackSound(index: index, name: index, sha256: sha, url: '/sounds/$index');

String sha(String letter) => List.filled(64, letter).join();

Uint8List oggBytes(int seed) => Uint8List.fromList([0x4f, 0x67, 0x67, 0x53, seed]);

typedef PackSoundsHarness = ({
  PackSounds sounds,
  FakePackSoundsRepository repository,
  PackSoundCache cache,
  Directory directory,
});

PackSoundsHarness packSoundsHarness({DateTime Function()? clock}) {
  final directory = Directory.systemTemp.createTempSync('pack_sounds_test');
  addTearDown(() => directory.deleteSync(recursive: true));
  final cache = PackSoundCache(FileDiskCache(directory: () async => directory), clock: clock);
  final repository = FakePackSoundsRepository();
  return (
    sounds: PackSounds(repository, cache),
    repository: repository,
    cache: cache,
    directory: directory,
  );
}

List<String> cachedFiles(Directory directory) => [
  for (final entity in directory.listSync())
    if (entity is File) entity.uri.pathSegments.last,
]..sort();
