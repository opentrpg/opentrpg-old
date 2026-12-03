import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/characters/ui/character_avatar.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

Future<void> _pump(WidgetTester tester, Size size, {double textScale = 1}) async {
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  await pumpRealApp(
    tester,
    location: '/characters/ch1',
    size: size,
    fakes: AppFakes(
      campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.dm)]),
      characters: FakeCharactersRepository(
        isDm: true,
        characters: [
          makeCharacterJson(name: 'Rosel Hondovalle', ownerUserId: null, status: 'Active'),
        ],
      ),
      catalog: FakeCatalogRepository(),
    ),
  );
  await tester.tap(find.byKey(const Key('tab-detail')));
  await tester.pumpAndSettle();
}

Rect _rect(WidgetTester tester, String key) => tester.getRect(find.byKey(Key(key)));

void main() {
  testWidgets('on the PC: one row with the identity, the status and "Edit sheet" on the right', (
    tester,
  ) async {
    await _pump(tester, const Size(1400, 900));

    final header = _rect(tester, 'character-header');
    final identity = _rect(tester, 'character-identity');
    final edit = _rect(tester, 'character-edit');
    final avatar = tester.getRect(
      find.descendant(
        of: find.byKey(const Key('character-header')),
        matching: find.byType(CharacterAvatar),
      ),
    );
    expect(find.text('NPC'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(
      _rect(tester, 'character-status').center.dy,
      closeTo(_rect(tester, 'character-owner').center.dy, 4),
    );
    expect(identity.left, greaterThan(avatar.right));
    expect(edit.right, closeTo(header.right, 1));
    expect(edit.left, greaterThan(identity.right));
    expect(edit.center.dy, closeTo(avatar.center.dy, 12));
    expect(find.text('Rosel Hondovalle'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('on the phone and with large text "Edit sheet" goes below, without clipping', (
    tester,
  ) async {
    await _pump(tester, const Size(360, 800), textScale: 1.6);

    final identity = _rect(tester, 'character-identity');
    final edit = _rect(tester, 'character-edit');
    expect(edit.top, greaterThanOrEqualTo(identity.bottom));
    expect(edit.left, closeTo(identity.left, 1));
    expect(edit.right, lessThanOrEqualTo(360));
    expect(tester.takeException(), isNull);
  });
}
