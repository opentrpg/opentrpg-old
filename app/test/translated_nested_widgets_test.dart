import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/class_facts.dart';
import 'package:opentrpg_dnd5e/catalog/ui/option_detail_page.dart';

import 'catalog_fixtures.dart';
import 'translated_content_class_fixtures.dart';
import 'translated_nested_catalog_fixtures.dart';

Widget _app(Widget home) => MaterialApp(
  localizationsDelegates: coreLocalizationsDelegates,
  home: Scaffold(body: home),
);

void main() {
  testWidgets('a translated option shows its original name and plain trigger', (tester) async {
    final repository = repositoryCatalog()
      ..optionDetails['lumen-steady'] = OptionDetail.fromJson(lumenSteadyJson);
    await tester.pumpWidget(
      scopeCatalog(repository, _app(const OptionDetailPage(index: 'lumen-steady'))),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mano firme'), findsWidgets);
    expect(find.byKey(const Key('original-name-suffix')), findsOneWidget);
    expect(find.text('Steady Hand'), findsOneWidget);
    expect(find.byKey(const Key('original-text-toggle')), findsOneWidget);
    await tester.tap(find.byKey(const Key('original-text-toggle')));
    await tester.pumpAndSettle();
    expect(find.text('When you aim'), findsOneWidget);
  });

  testWidgets('a class resource shows its original name only when it differs', (tester) async {
    final keeper = ClassDetail.fromJson(nidusKeeperJson);
    final sparks = keeper.resources.single;
    await tester.pumpWidget(
      _app(
        Column(
          children: [
            ClassResourceEntry(resource: sparks),
            ClassResourceEntry(
              resource: ClassResource.fromJson({
                ...(nidusKeeperJson['resources']! as List).single as Map<String, dynamic>,
                'originalName': null,
              }),
            ),
          ],
        ),
      ),
    );
    expect(find.text('Sparks'), findsOneWidget);
    expect(find.byKey(const Key('original-name-suffix')), findsOneWidget);
  });
}
