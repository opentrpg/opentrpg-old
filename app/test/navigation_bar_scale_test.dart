import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';

/// Loads the bundled body face (the labels of the bars) instead of the
/// square test font, so the widths are the real ones.
Future<void> _loadFonts() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

/// Every label of the bar [barKey] lies on a single line.
void _expectOneLineLabels(WidgetTester tester, String barKey, List<String> labels) {
  final bar = find.byKey(Key(barKey));
  expect(bar, findsOneWidget);
  for (final label in labels) {
    final paragraph = tester.renderObject<RenderParagraph>(
      find
          .descendant(
            of: find.descendant(of: bar, matching: find.text(label)),
            matching: find.byType(RichText),
            matchRoot: true,
          )
          .first,
    );
    final line = paragraph.getFullHeightForCaret(const TextPosition(offset: 0));
    expect(paragraph.size.height, lessThan(line * 1.5), reason: '"$label" en dos líneas');
    expect(paragraph.didExceedMaxLines, isFalse, reason: label);
  }
}

void main() {
  setUpAll(_loadFonts);

  for (final scale in [1.0, 1.3]) {
    group('a ${scale}x en 400 dp', () {
      testWidgets('la barra de la app no parte ninguna etiqueta', (tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        await pumpRealApp(
          tester,
          location: '/',
          size: const Size(400, 860),
          theme: AppTheme.dark(),
          fakes: AppFakes(campaigns: FakeCampaignsRepository(campaigns: [makeCampaign()])),
        );
        _expectOneLineLabels(tester, 'app-nav-bar', [
          'Campañas',
          'Compendio',
          'Dados',
          'Biblioteca',
          'Perfil',
        ]);
        // The text of the screen keeps the system's scale.
        expect(
          MediaQuery.textScalerOf(tester.element(find.byType(Scaffold).first)).scale(10),
          10 * scale,
        );
        expect(tester.takeException(), isNull);
      });

      for (final role in [CampaignRole.owner, CampaignRole.player]) {
        final dm = role.isAtLeastDm;
        testWidgets('la barra de la campaña (${dm ? 'DM' : 'jugador'}) no parte ninguna etiqueta', (
          tester,
        ) async {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          await pumpRealApp(
            tester,
            location: '/campaigns/c1/general',
            size: const Size(400, 860),
            theme: AppTheme.dark(),
            fakes: AppFakes(
              campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: role)]),
            ),
          );
          _expectOneLineLabels(tester, 'campaign-mode-bar', [
            dm ? 'Mesa del DM' : 'Mi sesión',
            'Personajes',
            'Campaña',
          ]);
          expect(tester.takeException(), isNull);
        });
      }
    });
  }
}
