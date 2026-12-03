import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_repository.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/sessions/data/models.dart';
import 'package:opentrpg_core/features/sessions/data/sessions_repository.dart';

import 'helpers/fakes.dart';
import 'sessions_fixtures.dart';

void main() {
  group('sessions repository: HTTP contract', () {
    late RecordingAdapter adapter;
    late SessionsRepository repository;

    setUp(() {
      adapter = RecordingAdapter();
      repository = SessionsRepository(
        ApiClient(
          baseUrl: 'http://localhost',
          dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
        ),
      );
    });

    test('create sends startsAt in UTC and omits empty fields', () async {
      adapter.body = sessionJson();
      await repository.create(
        'c1',
        SessionDraft(title: 'T', startsAt: DateTime.utc(2026, 10, 10, 18), location: '  '),
      );
      final request = adapter.requests.single;
      expect((request.method, request.path), ('POST', '/api/v1/campaigns/c1/sessions'));
      expect(request.data, {'title': 'T', 'startsAt': '2026-10-10T18:00:00.000Z'});
    });

    test('list also asks for the past ones', () async {
      adapter.body = [sessionJson()];
      final sessions = await repository.list('c1');
      expect(adapter.requests.single.queryParameters, {'includePast': true});
      expect(sessions.single.id, 's1');
    });

    test('rsvp, summary, notice and journal use the contract routes', () async {
      adapter.body = sessionJson();
      await repository.rsvp('s1', RsvpStatus.no, comment: ' Trip ');
      expect(adapter.requests.last.method, 'PUT');
      expect(adapter.requests.last.path, '/api/v1/sessions/s1/rsvp');
      expect(adapter.requests.last.data, {'status': 'No', 'comment': 'Trip'});

      await repository.setSummary('s1', '');
      expect(adapter.requests.last.path, '/api/v1/sessions/s1/summary');
      expect(adapter.requests.last.data, {'summaryMarkdown': ''});

      await repository.notify('s1', subject: 'Subject', message: 'Message');
      expect(adapter.requests.last.path, '/api/v1/sessions/s1/notify');
      expect(adapter.requests.last.data, {'subject': 'Subject', 'message': 'Message'});

      adapter.body = {
        'items': [
          {
            'id': 's1',
            'number': 1,
            'title': 'T',
            'startsAt': '2026-10-10T18:00:00+00:00',
            'startsAtLocal': '2026-10-10T20:00:00+02:00',
            'status': 'Done',
            'summaryMarkdown': 'Text',
            'summaryUpdatedAt': null,
          },
        ],
        'total': 1,
        'page': 1,
        'pageSize': 100,
      };
      final page = await repository.journal('c1');
      expect(adapter.requests.last.path, '/api/v1/campaigns/c1/journal');
      expect(page.items.single.summaryMarkdown, 'Text');

      adapter.body = [sessionJson()];
      await repository.mySessions();
      expect(adapter.requests.last.path, '/api/v1/me/sessions');
    });

    test('campaign settings and profile send only the given fields', () async {
      final campaigns = CampaignsRepository(
        ApiClient(
          baseUrl: 'http://localhost',
          dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
        ),
      );
      adapter.body = {
        'id': 'c1',
        'name': 'N',
        'description': '',
        'ownerId': 'o',
        'ownerDisplayName': 'O',
        'myRole': 'DM',
        'members': [],
        'createdAt': '2026-01-01T00:00:00Z',
        'updatedAt': '2026-01-01T00:00:00Z',
        'timeZoneId': 'Asia/Tokyo',
        'reminderOffsetsMinutes': [60],
      };
      final updated = await campaigns.updateSettings('c1', reminderOffsetsMinutes: [60]);
      expect(adapter.requests.last.method, 'PATCH');
      expect(adapter.requests.last.path, '/api/v1/campaigns/c1/settings');
      expect(adapter.requests.last.data, {
        'reminderOffsetsMinutes': [60],
      });
      expect(updated.timeZoneId, 'Asia/Tokyo');
      expect(updated.reminderOffsetsMinutes, [60]);

      final auth = AuthRepository(
        ApiClient(
          baseUrl: 'http://localhost',
          dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
        ),
        FakeTokenStorage(),
      );
      adapter.body = {
        'id': 'u1',
        'email': 'user@example.com',
        'displayName': 'X',
        'role': 'User',
        'isActive': true,
        'hasPassword': true,
        'createdAt': '2026-01-01T00:00:00Z',
        'notificationsEnabled': false,
      };
      final user = await auth.updateProfile(notificationsEnabled: false);
      expect(adapter.requests.last.method, 'PATCH');
      expect(adapter.requests.last.path, '/api/v1/auth/me');
      expect(adapter.requests.last.data, {'notificationsEnabled': false});
      expect(user.notificationsEnabled, isFalse);
    });
  });
}
