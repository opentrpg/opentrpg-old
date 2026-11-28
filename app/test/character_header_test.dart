import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/characters/ui/character_avatar.dart';

import 'helpers/app_pump.dart';
import 'helpers/catalog_fakes.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

/// The header of "Detalle": the portrait, the identity with the status beside
/// it and "Editar hoja" in one row; on a phone the button goes under the
/// identity, never cut.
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
  testWidgets('en la PC: una fila con la identidad, el estado y "Editar hoja" a la derecha', (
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
    expect(find.text('PNJ'), findsOneWidget);
    expect(find.text('Activo'), findsOneWidget);
    // The status sits in line with who plays it, beside the portrait.
    expect(
      _rect(tester, 'character-status').center.dy,
      closeTo(_rect(tester, 'character-owner').center.dy, 4),
    );
    expect(identity.left, greaterThan(avatar.right));
    // "Editar hoja" at the end of the same row, centred on the portrait.
    expect(edit.right, closeTo(header.right, 1));
    expect(edit.left, greaterThan(identity.right));
    expect(edit.center.dy, closeTo(avatar.center.dy, 12));
    // The name is in the app bar only.
    expect(find.text('Rosel Hondovalle'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('en el teléfono y con letra grande "Editar hoja" pasa debajo, sin recortarse', (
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
