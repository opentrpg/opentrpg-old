import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/network/api_client.dart';

/// `roll` or `ability` (`ActivityKinds` of the server).
enum ActivityKind {
  roll('roll'),
  ability('ability');

  const ActivityKind(this.apiValue);

  final String apiValue;

  static ActivityKind fromApi(Object? value) =>
      values.firstWhere((k) => k.apiValue == value, orElse: () => ActivityKind.roll);
}

/// What a player did at the table (`ActivityEntry`): a roll or an ability of
/// one of their characters.
class ActivityEntry {
  const ActivityEntry({
    required this.id,
    required this.kind,
    required this.title,
    this.detail,
    this.characterId,
    this.characterName,
    this.at,
  });

  factory ActivityEntry.fromJson(Map<String, dynamic> json) => ActivityEntry(
    id: '${json['id']}',
    kind: ActivityKind.fromApi(json['kind']),
    title: '${json['title'] ?? ''}',
    detail: json['detail'] as String?,
    characterId: json['characterId'] as String?,
    characterName: json['characterName'] as String?,
    at: DateTime.tryParse('${json['at'] ?? ''}'),
  );

  final String id;
  final ActivityKind kind;
  final String title;
  final String? detail;
  final String? characterId;
  final String? characterName;

  /// When it happened (server time), or null if missing.
  final DateTime? at;
}

/// `POST/GET /campaigns/{id}/activity`: the rolls and abilities the DMs see
/// live.
class ActivityRepository {
  ActivityRepository(this._client);

  final ApiClient _client;

  String _path(String campaignId) => '/api/v1/campaigns/$campaignId/activity';

  Future<void> log(
    String campaignId, {
    String? characterId,
    required ActivityKind kind,
    required String title,
    String? detail,
  }) async {
    await _client.dio.post<void>(
      _path(campaignId),
      data: {
        'characterId': ?characterId,
        'kind': kind.apiValue,
        'title': _clip(title, 120),
        'detail': ?(detail == null ? null : _clip(detail, 200)),
      },
    );
  }

  /// The latest entries, newest first (DMs only).
  Future<List<ActivityEntry>> list(String campaignId) async {
    final response = await _client.dio.get<List<dynamic>>(_path(campaignId));
    return [
      for (final e in response.data ?? const [])
        if (e is Map<String, dynamic>) ActivityEntry.fromJson(e),
    ];
  }

  static String _clip(String text, int max) => text.length <= max ? text : text.substring(0, max);
}

final activityRepositoryProvider = Provider<ActivityRepository>(
  (ref) => ActivityRepository(ref.watch(apiClientProvider)),
);

/// The recent activity of a campaign, newest first (DMs only); refreshed by
/// `activity.logged`.
final activityHistoryProvider = FutureProvider.autoDispose.family<List<ActivityEntry>, String>(
  (ref, campaignId) => ref.watch(activityRepositoryProvider).list(campaignId),
  retry: (_, _) => null,
);
