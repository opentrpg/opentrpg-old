import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';
import 'package:opentrpg_dnd5e/characters/dnd5e_characters_repository.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'helpers/character_fakes.dart';
import 'characters_fixtures.dart';

void main() {
  group('CharactersRepository', () {
    late StatusAdapter adapter;
    late CharactersRepository repository;
    late Dnd5eCharactersRepository dnd5e;

    setUp(() {
      adapter = StatusAdapter();
      final client = ApiClient(
        baseUrl: 'http://localhost',
        dio: Dio(BaseOptions(baseUrl: 'http://localhost'))..httpClientAdapter = adapter,
      );
      repository = CharactersRepository(client);
      dnd5e = Dnd5eCharactersRepository(client);
    });

    test('PATCH sheet: 200 is Saved and 202 is PendingApproval', () async {
      adapter.status = 200;
      adapter.body = makeCharacterJson();
      final saved = await dnd5e.patchSheet('ch1', const SheetPatch(name: 'X'));
      expect(saved, isA<Saved>());
      expect(adapter.requests.last.path, '/api/v1/systems/dnd5e/characters/ch1/sheet');
      expect(adapter.requests.last.method, 'PATCH');
      expect(adapter.requests.last.data, {'name': 'X'});

      adapter.status = 202;
      adapter.body = makeChangeRequestJson();
      final pending = await dnd5e.patchSheet('ch1', const SheetPatch(name: 'X'));
      expect(pending, isA<PendingApproval>());
      expect((pending as PendingApproval).changeRequest.id, 'cr1');
    });

    test('create: the owner is sent only when given', () async {
      adapter.status = 201;
      adapter.body = makeCharacterJson();
      await repository.create('c1', name: 'A');
      expect(adapter.requests.last.data, {'name': 'A'});
      await repository.create('c1', name: 'B', owner: (userId: null));
      expect(adapter.requests.last.data, {'name': 'B', 'ownerUserId': null});
      await repository.create('c1', name: 'C', owner: (userId: 'p2'));
      expect(adapter.requests.last.data, {'name': 'C', 'ownerUserId': 'p2'});
    });

    test('requests are filtered by status and resolved', () async {
      adapter.status = 200;
      adapter.body = [makeChangeRequestJson()];
      final list = await repository.changeRequests('c1', status: ChangeRequestStatus.pending);
      expect(list.single.isPending, isTrue);
      expect(adapter.requests.last.queryParameters, {'status': 'Pending'});
      await repository.changeRequests('c1');
      expect(adapter.requests.last.queryParameters, isEmpty);

      adapter.body = makeChangeRequestJson(status: 'Rejected');
      await repository.reject('cr1', comment: 'No');
      expect(adapter.requests.last.path, '/api/v1/change-requests/cr1/reject');
      expect(adapter.requests.last.data, {'comment': 'No'});
      await repository.approve('cr1');
      expect(adapter.requests.last.data, <String, dynamic>{});
    });
  });
}
