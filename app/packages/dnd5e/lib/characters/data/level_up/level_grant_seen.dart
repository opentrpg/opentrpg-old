import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';

import '../../dnd5e_characters_repository.dart';
import '../../models.dart';

void acknowledgeLevelGrant(Ref ref, CharacterDetail character) {
  final auth = ref.read(authControllerProvider);
  final me = auth is AuthSignedIn ? auth.user.id : null;
  if (me == null || character.pendingLevelUpTo == null || character.ownerUserId != me) return;
  final repository = ref.read(dnd5eCharactersRepositoryProvider);
  unawaited(repository.markLevelGrantSeen(character.id).catchError((Object _) {}));
}
