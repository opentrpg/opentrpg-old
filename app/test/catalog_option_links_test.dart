import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' hide Page;
import 'package:opentrpg_core/core/ui/detail_text.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_dnd5e/catalog/data/models.dart';
import 'package:opentrpg_dnd5e/catalog/ui/option_detail_page.dart';

import 'catalog_fixtures.dart';
import 'helpers/catalog_fakes.dart';

const _optionJson = {
  'index': 'rt-main-keen',
  'name': 'Keen Lantern',
  'setId': 'feats',
  'setName': 'Feats',
  'description': ['You can read by [[spell:rt-main-glow|Lantern Glow]].'],
  'prerequisitesText': 'Wisdom 13',
  'trigger': 'When a lantern is lit',
  'category': null,
  'repeatable': false,
  'source': 'rt-main',
  'provenance': null,
  'language': 'en',
  'original': null,
};

FakeCatalogRepository _repository() =>
    repositoryCatalog()..optionDetails['rt-main-keen'] = OptionDetail.fromJson(_optionJson);

Widget _scope(FakeCatalogRepository repository, Widget home) => scopeCatalog(
  repository,
  MaterialApp(
    localizationsDelegates: coreLocalizationsDelegates,
    home: Scaffold(body: home),
  ),
);

Future<void> _tapLink(WidgetTester tester, String label) async {
  final selectable = find.byWidgetPredicate((w) => w.runtimeType.toString() == 'SelectableText');
  for (final widget in tester.widgetList(selectable)) {
    TapGestureRecognizer? recognizer;
    ((widget as dynamic).textSpan as TextSpan?)?.visitChildren((span) {
      if (span is TextSpan && span.text == label) {
        recognizer = span.recognizer as TapGestureRecognizer?;
      }
      return recognizer == null;
    });
    if (recognizer != null) {
      recognizer!.onTap!();
      await tester.pumpAndSettle();
      return;
    }
  }
  fail('No link $label');
}

void main() {
  testWidgets('the option detail shows set, prerequisites, trigger and the linked description', (
    tester,
  ) async {
    await tester.pumpWidget(_scope(_repository(), const OptionDetailPage(index: 'rt-main-keen')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('option-detail-name')), findsOneWidget);
    expect(find.text('Set: Feats', findRichText: true), findsOneWidget);
    expect(find.text('Prerequisites: Wisdom 13', findRichText: true), findsOneWidget);
    expect(find.text('Activates: When a lantern is lit', findRichText: true), findsOneWidget);
    expect(find.byKey(const Key('option-repeatable')), findsNothing);
    expect(find.text('You can read by Lantern Glow.'), findsOneWidget);
  });

  testWidgets('a feat link opens the option detail', (tester) async {
    await tester.pumpWidget(
      _scope(_repository(), Paragraphs.text('Take [[feat:rt-main-keen|Keen Lantern]].')),
    );
    await _tapLink(tester, 'Keen Lantern');

    expect(find.byType(OptionDetailPage), findsOneWidget);
    expect(find.text('Prerequisites: Wisdom 13', findRichText: true), findsOneWidget);
  });

  testWidgets('a spell link opens the spell detail', (tester) async {
    await tester.pumpWidget(_scope(_repository(), Paragraphs.text('Cast [[spell:fireball]].')));
    await _tapLink(tester, 'fireball');

    expect(find.text('A bright streak flashes from your pointing finger.'), findsOneWidget);
  });

  testWidgets('a condition link opens the condition sheet and an unknown type does nothing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _scope(
        _repository(),
        Paragraphs.text('You are [[condition:blinded|Blinded]] by [[lantern:old|the lantern]].'),
      ),
    );
    await _tapLink(tester, 'the lantern');
    expect(find.byKey(const Key('condition-sheet')), findsNothing);

    await _tapLink(tester, 'Blinded');
    expect(find.byKey(const Key('condition-sheet')), findsOneWidget);
    expect(find.text('A blinded creature cannot see.'), findsOneWidget);
  });
}
