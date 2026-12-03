import 'dart:convert';
import 'dart:typed_data';

import 'package:opentrpg_core/core/files/file_disk_cache.dart';

class PackSoundCache {
  PackSoundCache(this._files, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  static const manifestKey = 'manifest';
  static const keepFor = Duration(days: 30);

  final FileDiskCache _files;
  final DateTime Function() _clock;

  Future<String?> pathOf(String sha256) => _files.pathOf(sha256);

  Future<void> write(String sha256, Uint8List bytes) => _files.write(sha256, bytes);

  Future<void> prune(String campaignId, Set<String> hashes) async {
    final manifest = await _manifest();
    final now = _clock();
    manifest[campaignId] = (at: now, hashes: hashes);
    manifest.removeWhere((_, entry) => now.difference(entry.at) > keepFor);
    await _files.write(manifestKey, _encode(manifest));
    await _files.retain({manifestKey, for (final entry in manifest.values) ...entry.hashes});
  }

  Future<Map<String, ({DateTime at, Set<String> hashes})>> _manifest() async {
    try {
      final bytes = await _files.read(manifestKey);
      if (bytes == null) return {};
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      return {
        for (final MapEntry(:key, :value) in json.entries)
          key: (
            at: DateTime.parse((value as Map<String, dynamic>)['at'] as String),
            hashes: {for (final hash in value['hashes'] as List) hash as String},
          ),
      };
    } catch (_) {
      return {};
    }
  }

  static Uint8List _encode(Map<String, ({DateTime at, Set<String> hashes})> manifest) =>
      utf8.encode(
        jsonEncode({
          for (final MapEntry(:key, :value) in manifest.entries)
            key: {'at': value.at.toUtc().toIso8601String(), 'hashes': value.hashes.toList()},
        }),
      );
}
