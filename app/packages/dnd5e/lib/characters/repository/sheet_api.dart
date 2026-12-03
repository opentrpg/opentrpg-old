import '../data/retraining_models.dart';
import '../models.dart';
import 'repository_base.dart';

mixin CharacterSheetApi on Dnd5eRepositoryBase {
  Future<SheetSaveResult> patchSheet(String id, SheetPatch patch) async {
    final response = await client.dio.patch<Map<String, dynamic>>(
      '$dnd5eRoot/characters/$id/sheet',
      data: patch.toJson(),
    );
    if (response.statusCode == 202) {
      return PendingApproval(ChangeRequest.fromJson(response.data!));
    }
    return Saved(CharacterDetail.fromJson(response.data!));
  }

  Future<OriginChoices> originChoices(String id) async =>
      OriginChoices.fromJson(await jsonRequest('GET', '$dnd5eRoot/characters/$id/origin-choices'));

  Future<OriginChoices> saveOriginChoices(String id, List<LevelUpChoiceAnswer> answers) async =>
      OriginChoices.fromJson(
        await jsonRequest(
          'PUT',
          '$dnd5eRoot/characters/$id/origin-choices',
          data: {
            'choices': [for (final a in answers) a.toJson()],
          },
        ),
      );

  Future<InvalidChoices> invalidChoices(String id) async => InvalidChoices.fromJson(
    await jsonRequest('GET', '$dnd5eRoot/characters/$id/invalid-choices'),
  );

  Future<CharacterDetail> replaceInvalidChoices(
    String id,
    List<LevelUpChoiceAnswer> answers,
  ) async => CharacterDetail.fromJson(
    await jsonRequest(
      'POST',
      '$dnd5eRoot/characters/$id/invalid-choices',
      data: {
        'choices': [for (final a in answers) a.toJson()],
      },
    ),
  );

  Future<CharacterDetail> acknowledgeContentNotice(String id, String type, String index) async =>
      CharacterDetail.fromJson(
        await jsonRequest(
          'POST',
          '$dnd5eRoot/characters/$id/content-notices/acknowledge',
          data: {'type': type, 'index': index},
        ),
      );

  Future<Retraining> retraining(String id) async =>
      Retraining.fromJson(await jsonRequest('GET', '$dnd5eRoot/characters/$id/retraining'));

  Future<SheetSaveResult> retrain(
    String id, {
    required String choiceId,
    Map<String, int>? asi,
    String? feat,
    String? ability,
  }) async {
    final response = await client.dio.post<Map<String, dynamic>>(
      '$dnd5eRoot/characters/$id/retraining',
      data: {'choiceId': choiceId, 'asi': ?asi, 'feat': ?feat, 'ability': ?ability},
    );
    if (response.statusCode == 202) {
      return PendingApproval(ChangeRequest.fromJson(response.data!));
    }
    return Saved(CharacterDetail.fromJson(response.data!));
  }

  Future<SheetSaveResult> setItemEnhancements(
    String id,
    String itemId,
    List<String> options,
  ) async {
    final response = await client.dio.put<Map<String, dynamic>>(
      '$dnd5eRoot/characters/$id/items/$itemId/enhancements',
      data: {'options': options},
    );
    if (response.statusCode == 202) {
      return PendingApproval(ChangeRequest.fromJson(response.data!));
    }
    return Saved(CharacterDetail.fromJson(response.data!));
  }

  Future<SheetSaveResult> setCompanion(
    String id, {
    required String beastIndex,
    required String name,
    String? companionId,
    String? ability,
    String? archetype,
    int? hitDiceRolled,
  }) async {
    final response = await client.dio.put<Map<String, dynamic>>(
      companionPath(id, companionId),
      data: {
        'beastIndex': beastIndex,
        'name': name,
        'ability': ?ability,
        'archetype': ?archetype,
        'hitDiceRolled': ?hitDiceRolled,
      },
    );
    if (response.statusCode == 202) {
      return PendingApproval(ChangeRequest.fromJson(response.data!));
    }
    return Saved(CharacterDetail.fromJson(response.data!));
  }

  Future<CharacterDetail> addCompanion(
    String id, {
    required String beastIndex,
    required String name,
    String? ability,
    String? archetype,
  }) async => CharacterDetail.fromJson(
    await jsonRequest(
      'POST',
      '$dnd5eRoot/characters/$id/companions',
      data: {'beastIndex': beastIndex, 'name': name, 'ability': ?ability, 'archetype': ?archetype},
    ),
  );

  Future<CharacterDetail> setCompanionImprovements(
    String id,
    String companionId,
    Map<String, int> bonuses,
  ) async => CharacterDetail.fromJson(
    await jsonRequest(
      'PUT',
      '$dnd5eRoot/characters/$id/companions/$companionId/improvements',
      data: {'bonuses': bonuses},
    ),
  );

  Future<CharacterDetail> trackCompanionHp(
    String id, {
    int? delta,
    int? current,
    String? companionId,
  }) async => CharacterDetail.fromJson(
    await jsonRequest(
      'POST',
      '${companionPath(id, companionId)}/hp',
      data: {'delta': ?delta, 'current': ?current},
    ),
  );

  Future<void> deleteCompanion(String id, {String? companionId}) async {
    await client.dio.delete<void>(companionPath(id, companionId));
  }

  String companionPath(String id, String? companionId) => companionId == null
      ? '$dnd5eRoot/characters/$id/companion'
      : '$dnd5eRoot/characters/$id/companions/$companionId';
}
