import 'package:dio/dio.dart' show Options;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/cache/cached_result.dart';
import '../../../core/network/api_client.dart';
import '../../../core/characters/models.dart';

class CharactersRepository {
  CharactersRepository(this._client);

  final ApiClient _client;

  static const _api = '/api/v1';

  Future<Map<String, dynamic>> _json(String method, String path, {Object? data}) async {
    final response = await _client.dio.request<Map<String, dynamic>>(
      path,
      data: data,
      options: Options(method: method),
    );
    return response.data!;
  }

  static String characterPath(String id) => '$_api/characters/$id';

  Future<List<CharacterSummary>> listByCampaign(String campaignId) async =>
      (await _client.getCached(
        '$_api/campaigns/$campaignId/characters',
        parse: parseList(CharacterSummary.fromJson),
      )).data;

  Future<CharacterSummary> summary(String campaignId, String id) async => CharacterSummary.fromJson(
    await _json('GET', '$_api/campaigns/$campaignId/characters/$id'),
  );

  Future<CharacterDetail> create(
    String campaignId, {
    required String name,
    ({String? userId})? owner,
    Map<String, Object?>? system,
  }) async {
    final json = await _json(
      'POST',
      '$_api/campaigns/$campaignId/characters',
      data: {'name': name, if (owner != null) 'ownerUserId': owner.userId, 'system': ?system},
    );
    return CharacterDetail.fromJson(json);
  }

  Future<CharacterDetail> get(String id) async => (await _client.getCached(
    '$_api/characters/$id',
    parse: parseObject(CharacterDetail.fromJson),
  )).data;

  Future<ChangeRequest> submit(String id) async =>
      ChangeRequest.fromJson(await _json('POST', '$_api/characters/$id/submit'));

  Future<CharacterDetail> activate(String id) async =>
      CharacterDetail.fromJson(await _json('POST', '$_api/characters/$id/activate'));

  Future<CharacterDetail> setPortrait(String id, String? fileId) async => CharacterDetail.fromJson(
    await _json('PATCH', '$_api/characters/$id/portrait', data: {'fileId': fileId}),
  );

  Future<void> delete(String id) async {
    await _client.dio.delete<void>('$_api/characters/$id');
  }

  Future<CharacterDetail> setOwner(String id, String? ownerUserId) async =>
      CharacterDetail.fromJson(
        await _json('PUT', '$_api/characters/$id/owner', data: {'ownerUserId': ownerUserId}),
      );

  Future<RestRequest> requestRest(
    String id,
    String kind, {
    Map<String, Object?> payload = const {},
  }) async => RestRequest.fromJson(
    await _json('POST', '$_api/characters/$id/rest-requests', data: {'kind': kind, ...payload}),
  );

  Future<void> cancelRestRequest(String id) async {
    await _client.dio.delete<void>('$_api/characters/$id/rest-requests');
  }

  Future<List<ChangeRequest>> changeRequests(
    String campaignId, {
    ChangeRequestStatus? status,
  }) async {
    final result = await _client.getCached(
      '$_api/campaigns/$campaignId/change-requests',
      query: {'status': status?.apiValue},
      parse: parseList(ChangeRequest.fromJson),
    );
    return result.data;
  }

  Future<ChangeRequest> changeRequest(String id) async =>
      ChangeRequest.fromJson(await _json('GET', '$_api/change-requests/$id'));

  Future<ChangeRequest> approve(String id, {String? comment}) async => ChangeRequest.fromJson(
    await _json('POST', '$_api/change-requests/$id/approve', data: {'comment': ?comment}),
  );

  Future<ChangeRequest> reject(String id, {required String comment}) async =>
      ChangeRequest.fromJson(
        await _json('POST', '$_api/change-requests/$id/reject', data: {'comment': comment}),
      );

  Future<ChangeRequest> cancel(String id) async =>
      ChangeRequest.fromJson(await _json('POST', '$_api/change-requests/$id/cancel'));
}

final charactersRepositoryProvider = Provider<CharactersRepository>(
  (ref) => CharactersRepository(ref.watch(apiClientProvider)),
);
