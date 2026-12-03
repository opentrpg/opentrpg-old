import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/theme/app_theme.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/fakes.dart';

Future<void> _loadFonts() async {
  for (final (family, file) in [
    ('AtkinsonHyperlegibleNext', 'AtkinsonHyperlegibleNext.ttf'),
    ('Cinzel', 'Cinzel.ttf'),
  ]) {
    final bytes = File('assets/fonts/$file').readAsBytesSync();
    await (FontLoader(family)..addFont(Future.value(ByteData.view(bytes.buffer)))).load();
  }
}

const _longName = 'La Maldición de las Torres de Ébano';

RenderParagraph _paragraph(WidgetTester tester, Finder finder) => tester.renderObject(
  find.descendant(of: finder, matching: find.byType(RichText), matchRoot: true).first,
);

void main() {
  setUpAll(_loadFonts);

  test('the test name has 35 characters', () => expect(_longName.length, 35));

  for (final scale in [1.0, 1.3]) {
    for (final role in [CampaignRole.owner, CampaignRole.player]) {
      final who = role.isAtLeastDm ? 'DM' : 'jugador';
      testWidgets('at ${scale}x on 400 dp the 35-character name fits in the bar ($who)', (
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
        expect(title.didExceedMaxLines, isFalse, reason: 'the name is clipped');
        final line = title.getFullHeightForCaret(const TextPosition(offset: 0));
        expect(title.size.height, lessThan(line * 2.5), reason: 'more than two lines');
        final roleLine = _paragraph(tester, find.byKey(const Key('campaign-role')));
        expect(roleLine.didExceedMaxLines, isFalse);
        final roleBox = tester.getRect(find.byKey(const Key('campaign-role')));
        final seal = tester.getRect(find.byKey(const Key('realtime-status')));
        expect(seal.center.dy, closeTo(roleBox.center.dy, 2));
        expect(seal.left, greaterThanOrEqualTo(roleBox.right));
        final appBar = tester.getRect(find.byType(AppBar));
        expect(
          tester.getRect(find.byKey(const Key('campaign-title'))).bottom,
          lessThanOrEqualTo(appBar.bottom),
        );
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('on Home the campaign name is in Cinzel 400', (tester) async {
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
