import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import 'helpers/admin_content_helpers.dart';
import 'helpers/fakes.dart';

void main() {
  testWidgets('deleting asks for confirmation and calls the repository', (tester) async {
    final repository = await pumpContentPage(tester);

    await tester.tap(find.byKey(const Key('content-delete-reinos-ejemplo')));
    await tester.pumpAndSettle();
    expect(find.text('Delete pack'), findsWidgets);

    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.deleted, isEmpty);
    expect(find.byKey(const Key('content-pack-reinos-ejemplo')), findsOneWidget);

    await tester.tap(find.byKey(const Key('content-delete-reinos-ejemplo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-action')));
    await tester.pumpAndSettle();

    expect(repository.deleted, ['reinos-ejemplo']);
    expect(find.byKey(const Key('content-pack-reinos-ejemplo')), findsNothing);
    expect(find.text('Pack deleted.'), findsOneWidget);
  });

  testWidgets('an error when deleting is shown', (tester) async {
    final repository = await pumpContentPage(tester);
    repository.deleteError = dioError(404);

    await tester.tap(find.byKey(const Key('content-delete-reinos-ejemplo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-action')));
    await tester.pumpAndSettle();

    expect(find.text('The pack no longer exists.'), findsOneWidget);
  });

  testWidgets('a 409 on deleting explains why', (tester) async {
    final repository = await pumpContentPage(tester);
    repository.deleteError = dioError(
      409,
      data: {
        'title': 'Conflicto',
        'detail': 'Otro paquete depende de este: Paquete de Ejemplo.',
        'code': 'required-by',
      },
    );

    await tester.tap(find.byKey(const Key('content-delete-reinos-ejemplo')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-action')));
    await tester.pumpAndSettle();

    expect(find.text('Otro paquete depende de este: Paquete de Ejemplo.'), findsOneWidget);
    expect(repository.deleted, isEmpty);
  });
}
