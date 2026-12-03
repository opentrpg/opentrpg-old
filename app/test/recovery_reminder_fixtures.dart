import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/combat/recovery_reminder.dart';

import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

Map<String, dynamic> wizardJsonRecovery({
  List<Map<String, dynamic>>? resources,
  bool used = false,
}) => makeCharacterJson(
  status: 'Active',
  classes: const [
    {'classIndex': 'wizard', 'className': 'Wizard', 'level': 4},
  ],
  combat: makeCombatJson(
    spellSlots: [
      {'level': 1, 'max': 4, 'used': 3},
      {'level': 2, 'max': 3, 'used': 1},
    ],
    resources: resources ?? const [],
    classPanels: [
      {
        'classIndex': 'wizard',
        'level': 4,
        'data': {
          'arcaneRecovery': {'used': used, 'slotLevelsRecoverable': 2},
        },
      },
    ],
  ),
);

Future<FakeCharactersRepository> pumpRecovery(
  WidgetTester tester,
  Map<String, dynamic> json, {
  FakeCharactersRepository? repository,
}) async {
  final repo = repository ?? FakeCharactersRepository(characters: [json]);
  final character = CharacterDetail.fromJson(json);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(makeUser()))),
        ...fakeCharactersOverrides(repo),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(
              key: const Key('go'),
              onPressed: () => showRecoveryReminder(context, ref, character),
              child: const Text('go'),
            ),
          ),
        ),
      ),
    ),
  );
  await tester.tap(find.byKey(const Key('go')));
  await tester.pumpAndSettle();
  return repo;
}
