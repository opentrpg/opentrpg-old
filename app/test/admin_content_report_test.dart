import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/admin/domain/content_pack_report.dart';

import 'helpers/admin_content_helpers.dart';
import 'helpers/content_pack_fakes.dart';

const _reportJson = {
  'packId': 'mercaderes-ejemplo',
  'name': 'Mercaderes de ejemplo',
  'version': '2.0.0',
  'previousVersion': '1.0.0',
  'added': [
    {'type': 'spells', 'index': 'mercaderes-ejemplo-chispa', 'name': 'Chispa'},
  ],
  'changed': [
    {'type': 'feats', 'index': 'mercaderes-ejemplo-regateo', 'name': 'Regateo'},
  ],
  'removed': [
    {'type': 'items', 'index': 'mercaderes-ejemplo-farol', 'name': 'Farol'},
    {'type': 'spells', 'index': 'mercaderes-ejemplo-rocio', 'name': 'Rocío'},
  ],
  'renamed': [
    {'type': 'options', 'from': 'mercaderes-ejemplo-trato', 'to': 'mercaderes-ejemplo-pacto'},
  ],
  'affected': {
    'campaigns': [
      {
        'id': 'c1',
        'name': 'La Torre',
        'characters': [
          {
            'id': 'h1',
            'name': 'Vela',
            'owner': 'Lía',
            'uses': [
              {
                'type': 'feats',
                'index': 'mercaderes-ejemplo-regateo',
                'change': 'changed',
                'name': 'Regateo',
              },
              {
                'type': 'spells',
                'index': 'mercaderes-ejemplo-rocio',
                'change': 'removed',
                'name': 'Rocío',
              },
            ],
          },
        ],
      },
      {
        'id': 'c2',
        'name': 'El Puerto',
        'characters': [
          {
            'id': 'h2',
            'name': 'Brasa',
            'uses': [
              {
                'type': 'options',
                'index': 'mercaderes-ejemplo-trato',
                'change': 'renamed',
                'name': 'Trato',
              },
            ],
          },
        ],
      },
    ],
  },
  'kind': 'Content',
  'language': 'en',
  'translates': <String>[],
  'translated': null,
  'translationsWithoutTarget': <Object>[],
};

void main() {
  test('parses the reimport report', () {
    final report = ContentPackReport.fromJson(_reportJson);

    expect(
      (report.packId, report.version, report.previousVersion),
      ('mercaderes-ejemplo', '2.0.0', '1.0.0'),
    );
    expect(report.replacesInstalled, isTrue);
    expect(report.added.single.name, 'Chispa');
    expect(report.removed.map((e) => e.type), ['items', 'spells']);
    expect(report.renamed.single.to, 'mercaderes-ejemplo-pacto');
    expect(report.campaigns.map((c) => c.name), ['La Torre', 'El Puerto']);
    expect(report.affectedCharacters, 2);
    expect(report.name, 'Mercaderes de ejemplo');
    expect(report.campaigns.first.characters.single.owner, 'Lía');
    expect(report.campaigns.last.characters.single.owner, isNull);
    expect(report.campaigns.last.characters.single.uses.single.name, 'Trato');
    expect((report.isTranslation, report.translated), (false, null));
    expect(report.translationsWithoutTarget, isEmpty);

    final first = ContentPackReport.fromJson(const {
      'packId': 'a',
      'version': '1',
      'previousVersion': null,
    });
    expect(first.replacesInstalled, isFalse);
    expect(first.campaigns, isEmpty);
  });

  testWidgets('replacing an installed pack shows the report and imports with confirm', (
    tester,
  ) async {
    final repository = await pumpContentPage(
      tester,
      packs: [makeContentPack(id: 'mercaderes-ejemplo')],
    );
    repository.report = ContentPackReport.fromJson(_reportJson);

    await tester.tap(find.byKey(const Key('content-import')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('content-import-report')), findsOneWidget);
    expect(find.text('Replace Mercaderes de ejemplo 1.0.0 with 2.0.0'), findsOneWidget);
    expect(find.text('1 added · 1 changed · 2 removed · 1 renamed'), findsOneWidget);
    expect(find.text('New: Chispa'), findsOneWidget);
    expect(find.text('Changed: Regateo'), findsOneWidget);
    expect(find.text('Removed: Farol, Rocío'), findsOneWidget);
    expect(find.text('2 characters use what changed:'), findsOneWidget);
    expect(find.text('El Puerto'), findsOneWidget);
    expect(find.text('Vela · Lía'), findsOneWidget);
    expect(find.text('Has to review what changed in Regateo.'), findsOneWidget);
    expect(find.text('Has to choose another spell instead of Rocío.'), findsOneWidget);
    expect(find.text('Brasa · no player'), findsOneWidget);
    expect(find.text('Nothing to do: Trato moves over by itself.'), findsOneWidget);
    expect(find.textContaining('mercaderes-ejemplo'), findsNothing);
    expect(repository.imported, isEmpty);

    await tester.tap(find.byKey(const Key('content-report-confirm')));
    await tester.pumpAndSettle();

    expect(repository.confirms, [true]);
    expect(find.textContaining('imported: 3 items'), findsOneWidget);
  });

  testWidgets('cancelling the report imports nothing', (tester) async {
    final repository = await pumpContentPage(
      tester,
      packs: [makeContentPack(id: 'mercaderes-ejemplo')],
    );

    await tester.tap(find.byKey(const Key('content-import')));
    await tester.pumpAndSettle();
    expect(find.text('No character uses the changed content.'), findsOneWidget);

    await tester.tap(find.byKey(const Key('content-report-cancel')));
    await tester.pumpAndSettle();

    expect(repository.previewed, ['mercaderes-ejemplo.json']);
    expect(repository.imported, isEmpty);
  });

  testWidgets('a first import goes on without the report', (tester) async {
    final repository = await pumpContentPage(tester);

    await tester.tap(find.byKey(const Key('content-import')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('content-import-report')), findsNothing);
    expect(repository.previewed, ['mercaderes-ejemplo.json']);
    expect(repository.confirms, [false]);
  });
}
