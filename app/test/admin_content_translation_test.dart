import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/admin/domain/content_pack.dart';
import 'package:opentrpg_core/features/admin/domain/content_pack_report.dart';

import 'helpers/admin_content_helpers.dart';
import 'pack_translation_fixtures.dart';
import 'pack_translation_report_fixtures.dart';

List<ContentPack> get _packs => [
  for (final json in packListJson) ContentPack.fromJson(Map<String, dynamic>.from(json)),
];

Future<void> _tapImport(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('content-import')));
  await tester.pumpAndSettle();
}

void main() {
  test('the pack list and the import result read kind, language and targets', () {
    final translation = _packs.singleWhere((p) => p.id == 'nidus-es');
    expect((translation.isTranslation, translation.language), (true, 'es'));
    expect(translation.translates, ['nidus']);
    final content = _packs.singleWhere((p) => p.id == 'nidus');
    expect((content.isTranslation, content.language), (false, 'en'));
    expect(content.translates, isEmpty);

    final result = ContentPackImportResult.fromJson(translationImportJson);
    expect(
      (result.kind, result.language, result.translates.single),
      (ContentPackKind.translation, 'es', 'nidus'),
    );
    expect(result.counts, {'classes': 1, 'creatures': 1, 'items': 1, 'backgrounds': 1});
  });

  testWidgets('a translation pack is marked and names the packs it translates', (tester) async {
    await pumpContentPage(tester, packs: _packs);

    expect(find.byKey(const Key('content-translation-nidus-es')), findsOneWidget);
    expect(find.byKey(const Key('content-translation-srd-es-sample')), findsOneWidget);
    expect(find.byKey(const Key('content-translation-nidus')), findsNothing);
    expect(find.text('Translation · es'), findsNWidgets(2));
    expect(find.textContaining('Translates: Nidus Sample'), findsOneWidget);
    expect(find.textContaining('Translates: SRD 5.1'), findsOneWidget);
    expect(find.textContaining('Requires: nidus'), findsNothing);
  });

  testWidgets('the dry run of a translation pack shows its counts before importing', (
    tester,
  ) async {
    final repository = await pumpContentPage(
      tester,
      packs: _packs.where((p) => p.id != 'nidus-es').toList(),
      picked: (path: '/tmp/nidus-es.json', name: 'nidus-es.json'),
    );
    repository.report = ContentPackReport.fromJson(translationPreviewJson);

    await _tapImport(tester);

    expect(find.text('Import Nidus in Spanish 1.0.0'), findsOneWidget);
    expect(find.byKey(const Key('content-report-translation')), findsOneWidget);
    expect(find.text('Translation · es'), findsWidgets);
    expect(find.text('Translates: Nidus Sample'), findsOneWidget);
    expect(find.text('Translated elements:'), findsOneWidget);
    for (final label in ['1 class', '1 creature', '1 item', '1 background']) {
      expect(find.text(label), findsOneWidget);
    }
    expect(find.byKey(const Key('content-report-summary')), findsNothing);
    expect(find.byKey(const Key('content-report-without-target')), findsNothing);
    expect(repository.imported, isEmpty);

    await tester.tap(find.byKey(const Key('content-report-confirm')));
    await tester.pumpAndSettle();

    expect(repository.confirms, [false]);
  });

  testWidgets('a content pack that drops translated elements warns about them', (tester) async {
    final repository = await pumpContentPage(
      tester,
      packs: _packs,
      picked: (path: '/tmp/nidus.json', name: 'nidus.json'),
    );
    final report = ContentPackReport.fromJson(contentPreviewJson);
    repository.report = report;
    expect((report.isTranslation, report.translated), (false, null));

    await _tapImport(tester);

    expect(find.text('Replace Nidus Sample 1.0.0 with 1.0.1'), findsOneWidget);
    expect(find.text('0 added · 0 changed · 1 removed · 0 renamed'), findsOneWidget);
    expect(find.byKey(const Key('content-report-without-target')), findsOneWidget);
    expect(find.text('1 translation will be left without its element:'), findsOneWidget);
    expect(find.text('nidus-watcher (backgrounds)'), findsOneWidget);
  });
}
