import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_preferences.dart';

String lastCharacterKey(String campaignId) => 'campaign.$campaignId.lastCharacter';

class LastCharacterController extends Notifier<String?> {
  LastCharacterController(this.campaignId);

  final String campaignId;

  @override
  String? build() => ref.read(localPreferencesProvider)?.getString(lastCharacterKey(campaignId));

  void select(String characterId) {
    if (characterId == state) return;
    state = characterId;
    ref
        .read(localPreferencesProvider)
        ?.setString(lastCharacterKey(campaignId), characterId)
        .ignore();
  }
}

final lastCharacterProvider = NotifierProvider.family<LastCharacterController, String?, String>(
  LastCharacterController.new,
);
