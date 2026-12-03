import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/alerts/alert_settings.dart';
import '../../../core/systems/system_registry.dart';

final campaignSoundsProvider = Provider.autoDispose.family<bool, String>((ref, campaignId) {
  final audible = ref.watch(
    alertSettingsProvider.select((s) => s.enabled && s.sound && s.packSounds),
  );
  if (!audible) return false;
  final sounds = ref.watch(campaignSystemUiProvider(campaignId)).campaignSounds(campaignId);
  if (sounds == null) return false;
  ref.watch(sounds);
  return true;
});
