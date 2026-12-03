import 'package:flutter/foundation.dart';
import 'package:opentrpg_core/core/alerts/alert_cue.dart';

@immutable
class PackSound {
  const PackSound({
    required this.index,
    required this.name,
    required this.sha256,
    this.format = 'opus',
    this.durationMs = 0,
    this.url,
    this.source,
  });

  factory PackSound.fromJson(Map<String, dynamic> json) => PackSound(
    index: json['index'] as String,
    name: json['name'] as String? ?? '',
    sha256: json['sha256'] as String? ?? '',
    format: json['format'] as String? ?? 'opus',
    durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
    url: json['url'] as String?,
    source: json['source'] as String?,
  );

  final String index;
  final String name;
  final String sha256;
  final String format;
  final int durationMs;
  final String? url;
  final String? source;
}

@immutable
class EventSound {
  const EventSound({required this.event, required this.sound, this.source});

  factory EventSound.fromJson(Map<String, dynamic> json) => EventSound(
    event: json['event'] as String? ?? '',
    sound: json['sound'] as String? ?? '',
    source: json['source'] as String?,
  );

  final String event;
  final String sound;
  final String? source;
}

typedef SoundDownload = ({String? sha256, Uint8List? bytes});

@immutable
class CampaignSounds {
  const CampaignSounds({this.sounds = const {}, this.events = const {}});

  factory CampaignSounds.of(List<PackSound> sounds, List<EventSound> events) {
    final cues = {for (final cue in AlertCue.values) cue.id};
    return CampaignSounds(
      sounds: {
        for (final sound in sounds)
          if (sound.sha256.isNotEmpty) sound.index: sound,
      },
      events: {
        for (final event in events)
          if (cues.contains(event.event) && event.sound.isNotEmpty) event.event: event.sound,
      },
    );
  }

  final Map<String, PackSound> sounds;
  final Map<String, String> events;

  Set<String> get hashes => {for (final sound in sounds.values) sound.sha256};

  List<String> candidates({AlertCue? cue, String? elementSound}) => [
    if (elementSound != null && elementSound.isNotEmpty) elementSound,
    if (cue != null) ?events[cue.id],
  ];
}
