import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';

/// Loads the bundled faces instead of the square test font, so the widths
/// of the Cinzel names are the real ones.
Future<void> _loadFonts() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

/// 35 characters, the length of a long campaign name.
const _longName = 'La Maldición de las Torres de Ébano';

RenderParagraph _paragraph(WidgetTester tester, Finder finder) => tester.renderObject(
  find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true).first,
);

void main() {
  setUpAll(_loadFonts);

  test('el nombre de prueba tiene 35 caracteres', () => expect(_longName.length, 35));

  for (final scale in [1.0, 1.3]) {
    for (final role in [CampaignRole.owner, CampaignRole.player]) {
      final who = role.isAtLeastDm ? 'DM' : 'jugador';
      testWidgets('a ${scale}x en 400 dp el nombre de 35 caracteres cabe en la barra ($who)', (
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
            campaigns: FakeCampaignsRepository(
              campaigns: [makeCampaign(name: _longName, myRole: role)],
            ),
          ),
        );

        final title = _paragraph(tester, find.byKey(const Key('campaign-title')));
        expect(title.didExceedMaxLines, isFalse, reason: 'el nombre se recorta');
        final line = title.getFullHeightForCaret(const TextPosition(offset: 0));
        expect(title.size.height, lessThan(line * 2.5), reason: 'más de dos líneas');
        // The role and the "En vivo" seal share the line under the name.
        final roleLine = _paragraph(tester, find.byKey(const Key('campaign-role')));
        expect(roleLine.didExceedMaxLines, isFalse);
        final roleBox = tester.getRect(find.byKey(const Key('campaign-role')));
        final seal = tester.getRect(find.byKey(const Key('realtime-status')));
        expect(seal.center.dy, closeTo(roleBox.center.dy, 2));
        expect(seal.left, greaterThanOrEqualTo(roleBox.right));
        // Nothing of the title runs under the actions.
        final appBar = tester.getRect(find.byType(AppBar));
        expect(
          tester.getRect(find.byKey(const Key('campaign-title'))).bottom,
          lessThanOrEqualTo(appBar.bottom),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('en Inicio el nombre de la campaña va en Cinzel 400', (tester) async {
    await pumpRealApp(
      tester,
      location: '/',
      size: const Size(400, 860),
      theme: AppTheme.dark(),
      fakes: AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(name: _longName)]),
      ),
    );
    final name = tester.widget<Text>(find.byKey(const Key('campaign-name-c1')));
    expect(name.style?.fontWeight, FontWeight.w400);
    expect(name.style?.fontVariations, contains(const FontVariation.weight(400)));
    expect(name.style?.fontFamily, contains('Cinzel'));
    expect(tester.takeException(), isNull);
  });
}
