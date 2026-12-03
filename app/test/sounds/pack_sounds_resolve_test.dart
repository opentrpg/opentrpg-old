import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/alerts/alert_cue.dart';
import 'package:opentrpg_dnd5e/sounds/pack_sounds.dart';

import '../helpers/pack_sound_fakes.dart';

void main() {
  test('the element sound wins over the event sound of the campaign packs', () async {
    final (:sounds, :repository, cache: _, :directory) = packSoundsHarness();
    repository
      ..listed = [packSound('echo-bell', sha('a')), packSound('echo-gong', sha('b'))]
      ..events = const [EventSound(event: 'level-up', sound: 'echo-gong')];
    repository.served['echo-bell'] = (sha256: sha('a'), bytes: oggBytes(1));
    repository.served['echo-gong'] = (sha256: sha('b'), bytes: oggBytes(2));

    final element = await sounds.resolve('c1', cue: AlertCue.levelUp, elementSound: 'echo-bell');
    final event = await sounds.resolve('c1', cue: AlertCue.levelUp);

    expect(element, '${directory.path}/${sha('a')}');
    expect(event, '${directory.path}/${sha('b')}');
    expect(File(element!).readAsBytesSync(), oggBytes(1));
  });

  test('without an element or event sound the built-in cue is kept', () async {
    final (:sounds, :repository, cache: _, directory: _) = packSoundsHarness();
    repository.events = const [EventSound(event: 'rest', sound: 'missing')];

    expect(await sounds.resolve('c1', cue: AlertCue.levelUp), isNull);
    expect(await sounds.resolve('c1', cue: AlertCue.rest), isNull);
  });

  test('event names that are not cue ids are ignored', () {
    final sounds = CampaignSounds.of(
      [packSound('echo-bell', sha('a'))],
      const [
        EventSound(event: 'fanfare', sound: 'echo-bell'),
        EventSound(event: 'turn', sound: 'echo-bell'),
      ],
    );

    expect(sounds.events, {'turn': 'echo-bell'});
    expect(sounds.candidates(cue: AlertCue.dice), isEmpty);
  });

  test('a sound already cached by its sha256 is not downloaded again', () async {
    final (:sounds, :repository, :cache, :directory) = packSoundsHarness();
    repository.listed = [packSound('echo-bell', sha('a'))];
    await cache.write(sha('a'), oggBytes(1));

    final path = await sounds.resolve('c1', elementSound: 'echo-bell');

    expect(path, '${directory.path}/${sha('a')}');
    expect(repository.downloads, isEmpty);
  });

  test('loading a campaign prefetches its event sounds', () async {
    final (:sounds, :repository, cache: _, :directory) = packSoundsHarness();
    repository
      ..listed = [packSound('echo-bell', sha('a')), packSound('echo-gong', sha('b'))]
      ..events = const [
        EventSound(event: 'dice', sound: 'echo-gong'),
        EventSound(event: 'rest', sound: 'echo-gong'),
      ];
    repository.served['echo-gong'] = (sha256: sha('b'), bytes: oggBytes(2));

    await sounds.load('c1');

    expect([for (final d in repository.downloads) d.index], ['echo-gong']);
    expect(cachedFiles(directory), [sha('b'), 'manifest']);
  });

  test('an unlisted element sound revalidates with If-None-Match and keeps it on 304', () async {
    final (:sounds, :repository, cache: _, :directory) = packSoundsHarness();
    repository.served['old-bell'] = (sha256: sha('c'), bytes: oggBytes(3));

    final first = await sounds.resolve('c1', elementSound: 'old-bell');
    final second = await sounds.resolve('c1', elementSound: 'old-bell');
    repository.offline = true;
    final offline = await sounds.resolve('c1', elementSound: 'old-bell');

    expect(repository.downloads.map((d) => d.ifNoneMatch), [null, sha('c'), sha('c')]);
    expect(first, '${directory.path}/${sha('c')}');
    expect(second, first);
    expect(offline, first);
  });

  test('a sound that cannot be downloaded falls back to the built-in cue', () async {
    final (:sounds, :repository, cache: _, directory: _) = packSoundsHarness();
    repository
      ..listed = [packSound('echo-bell', sha('a'))]
      ..events = const [EventSound(event: 'turn', sound: 'echo-bell')]
      ..offline = true;

    expect(await sounds.resolve('c1', cue: AlertCue.turn), isNull);
  });
}
