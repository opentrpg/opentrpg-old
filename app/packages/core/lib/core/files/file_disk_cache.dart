import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import 'files_repository.dart';

class FileDiskCache {
  FileDiskCache({Future<Directory> Function()? directory})
    : _directory = directory ?? _defaultDirectory;

  final Future<Directory> Function() _directory;

  static Future<Directory> cacheDirectory(String name) async =>
      Directory('${(await getTemporaryDirectory()).path}/$name');

  static Future<Directory> _defaultDirectory() => cacheDirectory('file_cache');

  static String keyFor(String url) {
    final last = Uri.tryParse(url)?.pathSegments.lastOrNull ?? '';
    if (RegExp(r'^[A-Za-z0-9-]{8,64}$').hasMatch(last)) return last;
    return sha256.convert(utf8.encode(url)).toString();
  }

  Future<File> _file(String url) async => File('${(await _directory()).path}/${keyFor(url)}');

  Future<Uint8List?> read(String url) async {
    try {
      final file = await _file(url);
      return await file.exists() ? await file.readAsBytes() : null;
    } on FileSystemException {
      return null;
    }
  }

  Future<String?> pathOf(String url) async {
    try {
      final file = await _file(url);
      return await file.exists() && await file.length() > 0 ? file.path : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> retain(Set<String> urls) async {
    try {
      final directory = await _directory();
      if (!await directory.exists()) return;
      final keep = {for (final url in urls) keyFor(url)};
      await for (final entity in directory.list()) {
        if (entity is File && !keep.contains(entity.uri.pathSegments.last)) await entity.delete();
      }
    } catch (_) {}
  }

  Future<void> clear() async {
    try {
      final directory = await _directory();
      if (await directory.exists()) await directory.delete(recursive: true);
    } catch (_) {}
  }

  Future<void> write(String url, Uint8List bytes) async {
    try {
      final file = await _file(url);
      await file.parent.create(recursive: true);
      await file.writeAsBytes(bytes, flush: true);
      // ignore: empty_catches
    } on FileSystemException {}
  }
}

final fileDiskCacheProvider = Provider<FileDiskCache>((ref) => FileDiskCache());

typedef FileBytesLoader = Future<Uint8List> Function(String url);

final fileBytesLoaderProvider = Provider<FileBytesLoader>((ref) {
  final cache = ref.watch(fileDiskCacheProvider);
  final repository = ref.watch(filesRepositoryProvider);
  return (url) async {
    final cached = await cache.read(url);
    if (cached != null && cached.isNotEmpty) return cached;
    final bytes = await repository.fetchBytes(url);
    await cache.write(url, bytes);
    return bytes;
  };
});
