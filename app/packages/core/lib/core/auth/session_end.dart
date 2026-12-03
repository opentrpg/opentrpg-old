import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'user_dto.dart';

@immutable
class SessionEnd {
  const SessionEnd({required this.userId, required this.email, this.prompts = 1});

  final String userId;
  final String email;

  final int prompts;

  @override
  bool operator ==(Object other) =>
      other is SessionEnd &&
      other.userId == userId &&
      other.email == email &&
      other.prompts == prompts;

  @override
  int get hashCode => Object.hash(userId, email, prompts);
}

class SessionEndController extends Notifier<SessionEnd?> {
  @override
  SessionEnd? build() => null;

  void end(UserDto user) {
    final current = state;
    state = current == null
        ? SessionEnd(userId: user.id, email: user.email)
        : SessionEnd(userId: current.userId, email: current.email, prompts: current.prompts + 1);
  }

  void remind() {
    final current = state;
    if (current == null) return;
    state = SessionEnd(userId: current.userId, email: current.email, prompts: current.prompts + 1);
  }

  void clear() => state = null;
}

final sessionEndProvider = NotifierProvider<SessionEndController, SessionEnd?>(
  SessionEndController.new,
);

final sessionEndedProvider = Provider<bool>((ref) => ref.watch(sessionEndProvider) != null);

typedef SignInReturn = ({String userId, String email, String? location});

class SignInReturnController extends Notifier<SignInReturn?> {
  @override
  SignInReturn? build() => null;

  void remember(SignInReturn value) => state = value;

  void clear() => state = null;
}

final signInReturnProvider = NotifierProvider<SignInReturnController, SignInReturn?>(
  SignInReturnController.new,
);
