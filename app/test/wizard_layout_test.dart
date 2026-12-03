import 'dart:io';

import 'package:material_ui/material_ui.dart' hide Page;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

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
        await pumpWizard(
          tester,
          size: const Size(400, 860),
          methods: const [inventedPointBuy, inventedArray, inventedRoll],
        );
        await wizardName(tester);
        await wizardNext(tester);
        expectBodyFace700(
          tester,
          find.descendant(of: find.byKey(const Key('race-elf')), matching: find.text('Elf')),
        );
        await wizardTap(tester, find.byKey(const Key('race-elf')));
        await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
        await wizardNext(tester);
        expectBodyFace700(
          tester,
          find.descendant(
            of: find.byKey(const Key('class-fighter')),
            matching: find.text('Fighter'),
          ),
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('at ${scale}x the ability method fits on one line', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpWizard(
          tester,
          size: const Size(400, 860),
          methods: const [inventedPointBuy, inventedArray, inventedRoll],
        );
        await wizardName(tester);
        await wizardNext(tester);
        await wizardTap(tester, find.byKey(const Key('race-elf')));
        await wizardTap(tester, find.byKey(const Key('subrace-high-elf')));
        await wizardNext(tester);
        await wizardTap(tester, find.byKey(const Key('class-wizard')));
        await wizardNext(tester);

        for (final label in ['Invented buy', 'Invented list', 'Invented roll']) {
          final text = paragraph(tester, find.text(label));
          final line = text.getFullHeightForCaret(const TextPosition(offset: 0));
          expect(text.size.height, lessThan(line * 1.5), reason: '"$label" on several lines');
          expect(text.didExceedMaxLines, isFalse, reason: '"$label" clipped');
        }
        expect(find.text('Spend the invented points.'), findsOneWidget);
        await wizardTap(tester, find.text('Invented roll'));
        expect(find.byKey(const Key('wizard-method-help')), findsNothing);
        expect(find.byKey(const Key('roll-help')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });

      testWidgets(
        'at ${scale}x the equipment does not repeat the name and translates the choices',
        (tester) async {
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

          Finder headingText(int i, String text) => find.descendant(
            of: find.byKey(Key('equipment-choice-heading-$i')),
            matching: find.text(text),
          );
          final heading = headingText(0, '(a) chain mail or (b) leather armor');
          expect(heading, findsOneWidget);
          expect(tester.widget<EditableText>(heading).style.fontFamily, isNot(contains('Cinzel')));
          expect(
            headingText(1, '(a) a martial weapon and a shield or (b) two martial weapons'),
            findsOneWidget,
          );
          expect(wizardText(tester, 'equipment-option-title-1-0'), 'A martial weapon and a shield');
          expect(wizardText(tester, 'equipment-option-title-1-1'), 'Dos armas marciales');
          expect(find.byKey(const Key('equipment-option-original-1-0')), findsNothing);
          expect(find.byKey(const Key('equipment-option-original-0-0')), findsNothing);

          final chain = find.byKey(const Key('equipment-option-0-0'));
          expect(find.descendant(of: chain, matching: find.text('Chain mail')), findsOneWidget);
          expect(find.descendant(of: chain, matching: find.text('Chain Mail')), findsNothing);
          expect(
            find.descendant(of: chain, matching: find.byKey(const Key('detail-item-chain-mail'))),
            findsOneWidget,
          );
          expectBodyFace700(tester, find.byKey(const Key('equipment-option-title-0-0')));
          expect(find.text('Choose 2: Martial Weapons'), findsOneWidget);
          expect(tester.takeException(), isNull);
        },
      );
    }
  });
}
