import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/features/admin/data/admin_users_repository.dart';
import 'package:opentrpg_core/features/admin/data/content_packs_controller.dart';
import 'package:opentrpg_core/features/admin/data/content_packs_repository.dart';
import 'package:opentrpg_core/features/admin/domain/content_pack.dart';
import 'package:opentrpg_core/features/admin/ui/admin_content_page.dart';
import 'package:opentrpg_dnd5e/dnd5e_ui.dart';

import 'helpers/app_pump.dart';
import 'helpers/content_pack_fakes.dart';
import 'helpers/fakes.dart';

final contentAdmin = makeUser(
  id: 'admin',
  email: 'admin@example.com',
  displayName: 'Admin Demo',
  role: UserRole.admin,
);

void main() {
  test('contentPackErrors reads the list and also the per-field map', () {
    DioException badRequest(Object? errors) {
      final options = RequestOptions(path: '/x');
      return DioException(
        requestOptions: options,
        response: Response<dynamic>(
          requestOptions: options,
          statusCode: 400,
          data: {'errors': errors},
        ),
      );
    }

    expect(contentPackErrors(badRequest(['a: uno', 'b: dos'])), ['a: uno', 'b: dos']);
    expect(
      contentPackErrors(
        badRequest({
          'file': ['Falta el fichero del paquete.'],
        }),
      ),
      ['file: Falta el fichero del paquete.'],
    );
    expect(contentPackErrors(badRequest(null)), isEmpty);
    expect(contentPackErrors(dioError(500)), isEmpty);
    expect(contentPackErrors(StateError('x')), isEmpty);
  });

  test('ContentPack.fromJson and the count summary', () {
    final pack = ContentPack.fromJson({
      'id': 'p',
      'name': 'P',
      'version': '1',
      'importedAt': '2026-03-14T12:00:00Z',
      'counts': {'subclasses': 1, 'features': 4, 'items': 0, 'traits': 2, 'backgrounds': 1},
      'language': 'en',
      'kind': 'Content',
      'translates': <String>[],
    });
    expect(pack.importedAt, DateTime.utc(2026, 3, 14, 12));
    expect((pack.isTranslation, pack.language), (false, 'en'));
    expect(pack.translates, isEmpty);
    expect(
      contentPackCountsSummary(pack.counts, const Dnd5eUi()),
      '1 subclass · 4 class features · 2 racial traits · 1 background',
    );
    expect(contentPackCountsSummary(const {}, const Dnd5eUi()), isEmpty);
  });

  group('navigation', () {
    Future<void> pumpAdminApp(WidgetTester tester, {UserDto? user}) async {
      final packs = FakeContentPacksRepository([makeContentPack()]);
      await pumpRealApp(
        tester,
        location: '/admin/users',
        user: user ?? contentAdmin,
        overrides: [
          adminUsersRepositoryProvider.overrideWithValue(FakeAdminUsersRepository([contentAdmin])),
          contentPacksRepositoryProvider.overrideWithValue(packs),
        ],
      );
    }

    testWidgets('the users screen links to the content', (tester) async {
      await pumpAdminApp(tester);

      await tester.tap(find.byKey(const Key('admin-content')));
      await tester.pumpAndSettle();

      expect(find.byType(AdminContentPage), findsOneWidget);
      expect(find.byKey(const Key('content-pack-reinos-ejemplo')), findsOneWidget);
    });

    testWidgets('a user without the administrator role does not get into /admin/content', (
      tester,
    ) async {
      final router = await pumpRealApp(
        tester,
        location: '/admin/content',
        overrides: [
          contentPacksRepositoryProvider.overrideWithValue(FakeContentPacksRepository(const [])),
        ],
      );

      expect(find.byType(AdminContentPage), findsNothing);
      expect(locationOf(router), isNot('/admin/content'));
    });
  });
}
