import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';

class StressCharactersRepository implements CharactersRepository {
  StressCharactersRepository(List<Map<String, dynamic>> characters)
    : characters = {for (final c in characters) c['id'] as String: Map.of(c)};

  final Map<String, Map<String, dynamic>> characters;

  void setStress(String id, int stress) => characters[id]!['stress'] = stress;

  @override
  Future<List<CharacterSummary>> listByCampaign(String campaignId) async => [
    for (final json in characters.values)
      if (json['campaignId'] == campaignId) CharacterSummary.fromJson(json),
  ];

  @override
  Future<CharacterDetail> get(String id) async => CharacterDetail.fromJson(characters[id]!);

  @override
  Future<List<ChangeRequest>> changeRequests(
    String campaignId, {
    ChangeRequestStatus? status,
  }) async => const [];

  @override
  dynamic noSuchMethod(Invocation invocation) =>
      throw UnimplementedError('${invocation.memberName}');
}
