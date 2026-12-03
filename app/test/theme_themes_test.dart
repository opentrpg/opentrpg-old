import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';

import 'helpers/theme_helpers.dart';

void main() {
  group('themes', () {
    for (final entry in {'claro': AppTheme.light(), 'oscuro': AppTheme.dark()}.entries) {
      testWidgets('the ${entry.key} theme draws Card, StyledCard and FilledButton', (tester) async {
        var tapped = 0;
        await tester.pumpWidget(
          themed(
            entry.value,
            Column(
              children: [
                const Card(child: Text('Tarjeta')),
                FilledButton(onPressed: () {}, child: const Text('Acción')),
                StyledCard(onTap: () => tapped++, child: const Text('Pergamino')),
                StyledCard(stripe: AppTokens.dark.oldGold, child: const Text('Piedra')),
                const SectionHeader('Sección'),
                const RuneDivider(),
              ],
            ),
          ),
        );
        await tester.pump();

        expect(tester.takeException(), isNull);
        expect(find.byType(Card), findsOneWidget);
        expect(find.byType(StyledCard), findsNWidgets(2));
        expect(find.byType(FilledButton), findsOneWidget);
        expect(find.text('SECCIÓN'), findsOneWidget);
        expect(find.byType(RuneDivider), findsOneWidget);

        await tester.tap(find.text('Pergamino'));
        expect(tapped, 1);
      });
    }

    testWidgets('the Card is a frame in Notebook and raised stone in Signage', (tester) async {
      for (final (kind, fill) in [
        (AppStyleKind.notebook, Colors.transparent),
        (AppStyleKind.signage, AppTokens.dark.stoneRaised),
      ]) {
        await tester.pumpWidget(
          themed(AppTheme.dark(style: AppStyle(kind: kind)), const Card(child: Text('x'))),
        );
        await tester.pumpAndSettle();
        final material = tester.widget<Material>(
          find.descendant(of: find.byType(Card), matching: find.byType(Material)).first,
        );
        expect(material.color, fill, reason: kind.name);
      }
    });

    testWidgets('a selected StyledCard has an ember edge and an outline keeps its colour', (
      tester,
    ) async {
      await tester.pumpWidget(
        themed(
          AppTheme.dark(),
          Column(
            children: [
              const StyledCard(selected: true, child: Text('a')),
              StyledCard(outline: AppTokens.dark.blood, child: const Text('b')),
            ],
          ),
        ),
      );
      BorderSide sideOf(String text) =>
          (tester
                      .widget<Material>(
                        find.ancestor(of: find.text(text), matching: find.byType(Material)).first,
                      )
                      .shape!
                  as RoundedRectangleBorder)
              .side;
      expect(sideOf('a').color, AppTokens.dark.ember);
      expect(sideOf('b').color, AppTokens.dark.blood);
    });

    test('Cinzel is kept for names; titles and the body use Atkinson Hyperlegible Next', () {
      final theme = AppTheme.light();
      expect(theme.textTheme.titleLarge?.fontFamily, 'AtkinsonHyperlegibleNext');
      expect(theme.textTheme.headlineMedium?.fontFamily, 'AtkinsonHyperlegibleNext');
      expect(theme.textTheme.displayLarge?.fontFamily, 'Cinzel');
      expect(AppTypography.name(theme.textTheme.titleMedium).fontFamily, 'Cinzel');
      expect(theme.textTheme.bodyMedium?.fontFamily, 'AtkinsonHyperlegibleNext');
      expect(theme.textTheme.labelLarge?.fontFamily, 'AtkinsonHyperlegibleNext');
      expect(theme.textTheme.bodyMedium?.fontVariations, [const FontVariation.weight(400)]);
      expect(theme.textTheme.labelLarge?.fontVariations, [const FontVariation.weight(600)]);
    });

    test('the numeric style uses tabular figures', () {
      expect(AppTypography.numeric.fontFamily, 'AtkinsonHyperlegibleNext');
      expect(AppTypography.numeric.fontFeatures, contains(const FontFeature.tabularFigures()));
      final merged = AppTheme.dark().textTheme.titleMedium!.merge(AppTypography.numeric);
      expect(merged.fontFeatures, contains(const FontFeature.tabularFigures()));
      expect(merged.color, AppTokens.dark.bone);
    });

    testWidgets('the fonts are declared and bundled', (tester) async {
      final manifest = jsonDecode(await rootBundle.loadString('FontManifest.json')) as List;
      final families = {
        for (final f in manifest) (f as Map)['family'] as String: f['fonts'] as List,
      };
      expect(
        families.keys,
        containsAll([
          'Almendra',
          'SourceSans3',
          'Cinzel',
          'IMFellEnglish',
          'AtkinsonHyperlegibleNext',
          'Lora',
        ]),
      );
      expect(families.keys, isNot(contains('Alegreya')));
      for (final family in [
        ...TitleFont.values.map((f) => f.family),
        ...BodyFont.values.map((f) => f.family),
      ].nonNulls) {
        expect(families.keys, contains(family));
      }
      final assets = {
        for (final fonts in families.values)
          for (final font in fonts) (font as Map)['asset'] as String,
      };
      expect(
        assets,
        containsAll([
          'assets/fonts/Almendra-Regular.ttf',
          'assets/fonts/Almendra-Bold.ttf',
          'assets/fonts/SourceSans3.ttf',
          'assets/fonts/SourceSans3-Italic.ttf',
          'assets/fonts/Cinzel.ttf',
          'assets/fonts/IMFellEnglish-Regular.ttf',
          'assets/fonts/AtkinsonHyperlegibleNext.ttf',
          'assets/fonts/AtkinsonHyperlegibleNext-Italic.ttf',
          'assets/fonts/Lora.ttf',
          'assets/fonts/Lora-Italic.ttf',
        ]),
      );
      for (final asset in assets.where((a) => a.startsWith('assets/fonts/'))) {
        final data = await rootBundle.load(asset);
        expect(data.getUint32(0), 0x00010000, reason: asset);
      }
      for (final license in [
        'OFL-Almendra.txt',
        'OFL-SourceSans3.txt',
        'OFL-Cinzel.txt',
        'OFL-IMFellEnglish.txt',
        'OFL-AtkinsonHyperlegibleNext.txt',
        'OFL-Lora.txt',
      ]) {
        final text = await rootBundle.loadString('assets/licenses/$license');
        expect(text, contains('SIL Open Font License'), reason: license);
      }
    });

    testWidgets('context.tokens falls back to the brightness when the theme lacks the extension', (
      tester,
    ) async {
      late AppTokens tokens;
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(brightness: Brightness.dark),
          home: Builder(
            builder: (context) {
              tokens = context.tokens;
              return const SizedBox();
            },
          ),
        ),
      );
      expect(tokens, same(AppTokens.dark));
    });
  });
}
