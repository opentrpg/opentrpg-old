import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/auth/auth_controller.dart';
import 'package:opentrpg_core/core/auth/auth_state.dart';
import 'package:opentrpg_core/core/auth/user_dto.dart';
import 'package:opentrpg_core/features/admin/data/content_packs_repository.dart';
import 'package:opentrpg_core/features/admin/domain/content_pack.dart';
import 'package:opentrpg_core/features/admin/ui/admin_content_page.dart';

import 'content_pack_fakes.dart';
import 'fakes.dart';

final contentAdmin = makeUser(
  id: 'admin',
  email: 'admin@example.com',
  displayName: 'Admin Demo',
  role: UserRole.admin,
);

const contentPicked = (path: '/tmp/mercaderes-ejemplo.json', name: 'mercaderes-ejemplo.json');

Future<FakeContentPacksRepository> pumpContentPage(
  WidgetTester tester, {
  List<ContentPack>? packs,
  PickedPackFile? picked = contentPicked,
}) async {
  final repository = FakeContentPacksRepository(packs ?? [makeContentPack()]);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        authControllerProvider.overrideWith(() => FixedAuthController(AuthSignedIn(contentAdmin))),
        contentPacksRepositoryProvider.overrideWithValue(repository),
        contentPackPickerProvider.overrideWithValue(fakePackPicker(picked)),
        dnd5eSystemsOverride(),
      ],
      child: const MaterialApp(home: AdminContentPage()),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}
