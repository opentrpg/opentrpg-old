import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../helpers/pack_sound_fakes.dart';

void main() {
  test('files no longer listed for any loaded campaign are pruned', () async {
    final (:sounds, :repository, :cache, :directory) = packSoundsHarness();
    await cache.write(sha('a'), oggBytes(1));
    await cache.write(sha('z'), oggBytes(9));
    repository.listed = [packSound('one', sha('a'))];
    await sounds.load('c1');
    await cache.write(sha('b'), oggBytes(2));
    repository.listed = [packSound('two', sha('b'))];
    await sounds.load('c2');

    expect(cachedFiles(directory), [sha('a'), sha('b'), 'manifest']);

    repository.listed = const [];
    await sounds.load('c1');

    expect(cachedFiles(directory), [sha('b'), 'manifest']);
  });

  test('campaigns not loaded for 30 days stop keeping their files', () async {
    var now = DateTime.utc(2026, 12, 4);
    final (:sounds, :repository, :cache, :directory) = packSoundsHarness(clock: () => now);
    await cache.write(sha('a'), oggBytes(1));
    repository.listed = [packSound('one', sha('a'))];
    await sounds.load('c1');

    now = now.add(const Duration(days: 31));
    repository.listed = const [];
    await sounds.load('c2');

    expect(cachedFiles(directory), ['manifest']);
  });

  test('a missing or empty file is not a cache hit', () async {
    final (sounds: _, repository: _, :cache, :directory) = packSoundsHarness();
    File('${directory.path}/${sha('e')}').writeAsBytesSync(const []);

    expect(await cache.pathOf(sha('e')), isNull);
    expect(await cache.pathOf(sha('f')), isNull);
  });
}
