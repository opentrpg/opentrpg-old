import 'dart:io';

import 'package:flutter/material.dart' hide Page;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import 'wizard_fixtures.dart';

void main() {
  group('layout at 400 dp with the real fonts', () {
    setUpAll(() async {
      for (final (family, file) in [
        ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
        ('Cinzel', 'Cinzel.ttf'),
      ]) {
        final bytes = File('assets/fonts/$file').readAsBytesSync();
        await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
      }
    });

    RenderParagraph paragraph(WidgetTester tester, Finder finder) => tester.renderObject(
      find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true).first,
    );

    void expectBodyFace700(WidgetTester tester, Finder finder) {
      final style = paragraph(tester, finder).text.style!;
      expect(style.fontFamily, isNot(contains('Cinzel')));
      expect(style.fontWeight, FontWeight.w700);
    }

    for (final scale in [1.0, 1.3]) {
      testWidgets('at ${scale}x the options carry the title in Atkinson 700', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpWizard(tester, size: const Size(400, 860));
        await wizardName(tester);
        await wizardNext(tester);
        expectBodyFace700(
          tester,
          find.descendant(of: find.byKey(const Key('race-elf')), matching: find.text('Elfo')),
        );
        await wizardTap(tester, find.byKey(const Key('race-elf')));
        await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
        await wizardNext(tester);
        expectBodyFace700(
          tester,
          find.descendant(
            of: find.byKey(const Key('class-fighter')),
            matching: find.text('Guerrero'),
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('a ${scale}x el método de características cabe en una línea', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpWizard(tester, size: const Size(400, 860));
        await wizardName(tester);
        await wizardNext(tester);
        await wizardTap(tester, find.byKey(const Key('race-elf')));
        await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
        await wizardNext(tester);
        await wizardTap(tester, find.byKey(const Key('class-wizard')));
        await wizardNext(tester);

        for (final label in ['Puntos', 'Matriz', 'Tirada', 'Manual']) {
          final text = paragraph(tester, find.text(label));
          final line = text.getFullHeightForCaret(const TextPosition(offset: 0));
          expect(text.size.height, lessThan(line * 1.5), reason: '"$label" on several lines');
          expect(text.didExceedMaxLines, isFalse, reason: '"$label" clipped');
        }
        expect(
          find.text('Compra por puntos: reparte 27 puntos; cada puntuación va de 8 a 15.'),
          findsOneWidget,
        );
        await wizardTap(tester, find.text('Tirada'));
        expect(find.byKey(const Key('wizard-method-help')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets('a ${scale}x el equipo no repite el nombre y traduce las elecciones', (
        tester,
      ) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpWizard(tester, structured: true, size: const Size(400, 860));
        await wizardToBackground(tester, classIndex: 'fighter');
        await wizardTap(tester, find.byKey(const Key('wizard-background')));
        await wizardTap(tester, find.text('Acolyte').last);
        await wizardTap(tester, find.byKey(const Key('skill-athletics')));
        await wizardTap(tester, find.byKey(const Key('skill-perception')));
        await wizardNext(tester);
        expect(find.byKey(const Key('step-equipment')), findsOneWidget);

        final heading = find.byKey(const Key('equipment-choice-heading-0'));
        expect(
          wizardText(tester, 'equipment-choice-heading-0'),
          '(a) una cota de malla or (b) una armadura de cuero',
        );
        expect(paragraph(tester, heading).text.style!.fontFamily, isNot(contains('Cinzel')));
        expect(
          wizardText(tester, 'equipment-choice-heading-1'),
          '(a) un arma marcial y un escudo or (b) dos armas marciales',
        );
        expect(wizardText(tester, 'equipment-option-title-1-0'), 'Un arma marcial y un escudo');
        expect(wizardText(tester, 'equipment-option-title-1-1'), 'Dos armas marciales');
        final original = tester.widget<Text>(
          find.byKey(const Key('equipment-option-original-1-0')),
        );
        expect(original.data, 'A martial weapon and a shield');
        final context = tester.element(find.byKey(const Key('equipment-option-original-1-0')));
        expect(original.style!.color, context.tokens.boneMuted);
        expect(original.style!.fontSize, Theme.of(context).textTheme.bodySmall!.fontSize);
        expect(find.byKey(const Key('equipment-option-original-0-0')), findsNothing);

        final chain = find.byKey(const Key('equipment-option-0-0'));
        expect(find.descendant(of: chain, matching: find.text('Cota de malla')), findsOneWidget);
        expect(find.descendant(of: chain, matching: find.text('Chain Mail')), findsNothing);
        expect(
          find.descendant(of: chain, matching: find.byKey(const Key('detail-item-chain-mail'))),
          findsOneWidget,
        );
        expectBodyFace700(tester, find.byKey(const Key('equipment-option-title-0-0')));
        expect(find.text('Choose 2: armas marciales'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });
}
