import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/alerts/alert_cue.dart';
import 'package:opentrpg_core/core/catalog/catalog_sources.dart';
import 'package:opentrpg_core/core/files/file_disk_cache.dart';

import 'pack_sound_cache.dart';
import 'pack_sound_models.dart';
import 'pack_sounds_repository.dart';

export 'pack_sound_cache.dart';
export 'pack_sound_models.dart';
export 'pack_sounds_repository.dart';

class PackSounds {
  PackSounds(this._repository, this._cache);

  final PackSoundsRepository _repository;
  final PackSoundCache _cache;
  final Map<String, CampaignSounds> _campaigns = {};
  final Map<String, String> _unlisted = {};

  Future<CampaignSounds> load(String campaignId) async {
    final sounds = CampaignSounds.of(
      await _repository.sounds(campaignId),
      await _repository.eventSounds(campaignId),
    );
    _campaigns[campaignId] = sounds;
    for (final index in sounds.events.values.toSet()) {
      await _file(sounds, index);
    }
    await _cache.prune(campaignId, {...sounds.hashes, ..._unlisted.values});
    return sounds;
  }

  Future<String?> resolve(String campaignId, {AlertCue? cue, String? elementSound}) async {
    final sounds = _campaigns[campaignId] ?? await _loadQuietly(campaignId);
    for (final index in sounds.candidates(cue: cue, elementSound: elementSound)) {
      final path = await _file(sounds, index);
      if (path != null) return path;
    }
    return null;
  }

  Future<CampaignSounds> _loadQuietly(String campaignId) async {
    try {
      return await load(campaignId);
    } catch (_) {
      return const CampaignSounds();
    }
  }

  Future<String?> _file(CampaignSounds sounds, String index) async {
    final listed = sounds.sounds[index]?.sha256;
    if (listed != null) {
      return await _cache.pathOf(listed) ?? await _fetchQuietly(index, null);
    }
    final known = _unlisted[index];
    final cached = known == null ? null : await _cache.pathOf(known);
    return await _fetchQuietly(index, cached == null ? null : known, remember: true) ?? cached;
  }

  Future<String?> _fetchQuietly(String index, String? ifNoneMatch, {bool remember = false}) async {
    try {
      final download = await _repository.download(index, ifNoneMatch: ifNoneMatch);
      final sha = download.sha256;
      if (sha == null) return null;
      if (remember) _unlisted[index] = sha;
      final bytes = download.bytes;
      if (bytes != null && bytes.isNotEmpty) await _cache.write(sha, bytes);
      return await _cache.pathOf(sha);
    } catch (_) {
      return null;
    }
  }
}

final packSoundCacheProvider = Provider<PackSoundCache>(
  (ref) =>
      PackSoundCache(FileDiskCache(directory: () => FileDiskCache.cacheDirectory('pack_sounds'))),
);

final packSoundsProvider = Provider<PackSounds>(
  (ref) => PackSounds(ref.watch(packSoundsRepositoryProvider), ref.watch(packSoundCacheProvider)),
);

final campaignPackSoundsProvider = FutureProvider.autoDispose.family<CampaignSounds, String>((
  ref,
  campaignId,
) {
  ref.watch(campaignCatalogRevisionProvider(campaignId));
  return ref.watch(packSoundsProvider).load(campaignId);
}, retry: (retryCount, error) => null);
