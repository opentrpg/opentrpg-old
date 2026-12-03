import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../systems/system_registry.dart';
import 'alert_cue.dart';

typedef SoundResolver = Future<String?> Function(
  String campaignId, {
  AlertCue? cue,
  String? elementSound,
});

final soundResolverProvider = Provider<SoundResolver>(
  (ref) =>
      (campaignId, {cue, elementSound}) => ref
          .read(campaignSystemUiProvider(campaignId))
          .resolveSound(ref, campaignId: campaignId, cue: cue, elementSound: elementSound),
);
