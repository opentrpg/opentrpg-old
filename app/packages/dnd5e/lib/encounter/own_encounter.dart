import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'encounter_repository.dart';

class OwnCombatant {
  const OwnCombatant({
    required this.id,
    required this.characterId,
    required this.name,
    this.initiative,
    this.initiativeBonus = 0,
    this.isActive = false,
  });

  factory OwnCombatant.fromJson(Map<String, dynamic> json) => OwnCombatant(
    id: json['id']?.toString() ?? '',
    characterId: json['characterId']?.toString() ?? '',
    name: json['name'] is String ? json['name'] as String : '?',
    initiative: (json['initiative'] as num?)?.toInt(),
    initiativeBonus: (json['initiativeBonus'] as num?)?.toInt() ?? 0,
    isActive: json['isActive'] == true,
  );

  final String id;
  final String characterId;
  final String name;
  final int? initiative;
  final int initiativeBonus;
  final bool isActive;
}

class OwnEncounter {
  const OwnEncounter({this.round = 1, this.turnsStarted = false, this.combatants = const []});

  factory OwnEncounter.fromJson(Object? json) {
    if (json is! Map) return const OwnEncounter();
    final list = json['combatants'];
    return OwnEncounter(
      round: (json['round'] as num?)?.toInt() ?? 1,
      turnsStarted: json['turnsStarted'] == true,
      combatants: [
        if (list is List)
          for (final c in list)
            if (c is Map) OwnCombatant.fromJson(Map<String, dynamic>.from(c)),
      ],
    );
  }

  final int round;
  final bool turnsStarted;
  final List<OwnCombatant> combatants;

  OwnCombatant? waitingFor(String characterId) {
    for (final c in combatants) {
      if (c.characterId == characterId && c.initiative == null) return c;
    }
    return null;
  }
}

Duration? _noRetry(int retryCount, Object error) => null;

class OwnEncounterController extends AsyncNotifier<OwnEncounter> {
  OwnEncounterController(this.campaignId);

  final String campaignId;

  @override
  Future<OwnEncounter> build() => ref.read(encounterRepositoryProvider).mine(campaignId);

  Future<void> setInitiative(String combatantId, int initiative) async {
    state = AsyncData(
      await ref
          .read(encounterRepositoryProvider)
          .setOwnInitiative(campaignId, combatantId, initiative),
    );
  }
}

final ownEncounterProvider = AsyncNotifierProvider.autoDispose
    .family<OwnEncounterController, OwnEncounter, String>(
      OwnEncounterController.new,
      retry: _noRetry,
    );
