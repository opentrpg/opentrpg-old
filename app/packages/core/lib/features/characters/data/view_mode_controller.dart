import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/local_preferences.dart';

enum CharacterView { combat, detail }

String characterTabKey(String characterId) => 'character.$characterId.tab';

String characterMainViewKey(String characterId) => 'character.$characterId.mainView';

String legacyCharacterViewKey(String characterId) => 'character.$characterId.view';

class CharacterTabController extends Notifier<String?> {
  CharacterTabController(this.characterId);

  final String characterId;

  @override
  String? build() => ref.read(localPreferencesProvider)?.getString(characterTabKey(characterId));

  void select(String tabId) {
    if (tabId == state) return;
    state = tabId;
    ref.read(localPreferencesProvider)?.setString(characterTabKey(characterId), tabId).ignore();
  }
}

final characterTabProvider = NotifierProvider.family<CharacterTabController, String?, String>(
  CharacterTabController.new,
);

class CharacterViewController extends Notifier<CharacterView> {
  CharacterViewController(this.characterId);

  final String characterId;

  @override
  CharacterView build() {
    final prefs = ref.read(localPreferencesProvider);
    final stored = prefs?.getString(characterMainViewKey(characterId));
    for (final view in CharacterView.values) {
      if (view.name == stored) return view;
    }
    final oldTab = prefs?.getString(characterTabKey(characterId));
    if (oldTab == 'combat') return CharacterView.combat;
    if (oldTab != null) return CharacterView.detail;
    return prefs?.getString(legacyCharacterViewKey(characterId)) == 'combat'
        ? CharacterView.combat
        : CharacterView.detail;
  }

  void select(CharacterView view) {
    if (view == state) return;
    state = view;
    ref
        .read(localPreferencesProvider)
        ?.setString(characterMainViewKey(characterId), view.name)
        .ignore();
  }
}

final characterViewProvider =
    NotifierProvider.family<CharacterViewController, CharacterView, String>(
      CharacterViewController.new,
    );

class PlayerSessionTabController extends Notifier<bool> {
  PlayerSessionTabController(this.characterId);

  final String characterId;

  @override
  bool build() => true;

  void select(bool onSession) => state = onSession;
}

final playerSessionTabProvider = NotifierProvider.family<PlayerSessionTabController, bool, String>(
  PlayerSessionTabController.new,
);
