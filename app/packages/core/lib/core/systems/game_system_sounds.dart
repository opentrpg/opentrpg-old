import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../alerts/alert_cue.dart';

mixin GameSystemSounds {
  ProviderListenable<Object?>? campaignSounds(String campaignId) => null;

  Future<String?> resolveSound(
    Ref ref, {
    required String campaignId,
    AlertCue? cue,
    String? elementSound,
  }) async => null;
}
