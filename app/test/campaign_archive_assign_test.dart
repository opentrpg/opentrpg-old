import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/network/connectivity.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';

import 'helpers/app_pump.dart';
import 'helpers/campaign_archive_helpers.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';

void main() {
  group('asignar personajes', () {
    Future<FakeCharactersRepository> pumpAssign(WidgetTester tester, {bool offline = false}) async {
      final characters = FakeCharactersRepository(
        characters: [
          importedCharacterJson('i1', 'Guerrera'),
          importedCharacterJson('i2', 'Tejedora', previous: 'Bruno'),
          importedCharacterJson('n1', 'Posadera', previous: null),
        ],
      );
      await pumpRealApp(
        tester,
        location: '/campaigns/c9/assign-characters',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(id: 'c9')]),
          characters: characters,
        ),
        overrides: [if (offline) connectivityProvider.overrideWith(OfflineConnectivity.new)],
      );
      return characters;
    }

    testWidgets('lista los personajes sin asignar con su antiguo jugador y asigna uno', (
      tester,
    ) async {
      final characters = await pumpAssign(tester);

      expect(find.text('Guerrera'), findsOneWidget);
      expect(find.text('Previously played by Bruno'), findsOneWidget);
      expect(find.text('Posadera'), findsNothing);

      await tester.tap(find.byKey(const Key('assign-select-i1')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Beto').last);
      await tester.pumpAndSettle();

      expect(characters.ownerChanges.single, (id: 'i1', ownerUserId: 'p2'));
      expect(find.byKey(const Key('assign-i1')), findsNothing);
      expect(find.text('Guerrera assigned.'), findsOneWidget);
    });

    testWidgets('se puede dejar como PNJ', (tester) async {
      final characters = await pumpAssign(tester);

      await tester.tap(find.byKey(const Key('assign-select-i2')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Leave as NPC').last);
      await tester.pumpAndSettle();

      expect(characters.ownerChanges.single, (id: 'i2', ownerUserId: null));
    });

    testWidgets('sin conexión los selectores están deshabilitados', (tester) async {
      final characters = await pumpAssign(tester, offline: true);

      final select = tester.widget<DropdownButtonFormField<String>>(
        find.byKey(const Key('assign-select-i1')),
      );
      expect(select.onChanged, isNull);
      await tester.tap(find.byKey(const Key('assign-select-i1')), warnIfMissed: false);
      await tester.pumpAndSettle();
      expect(characters.ownerChanges, isEmpty);
    });
  });

  group('aviso de personajes sin asignar', () {
    testWidgets('el dueño ve cuántos faltan y el aviso abre la asignación', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c9/general',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(id: 'c9')]),
          characters: FakeCharactersRepository(
            characters: [
              importedCharacterJson('i1', 'Guerrera'),
              importedCharacterJson('i2', 'Tejedora'),
            ],
          ),
        ),
      );

      expect(find.text('2 characters unassigned'), findsOneWidget);
      await tester.tap(find.byKey(const Key('unassigned-characters-banner')));
      await tester.pumpAndSettle();
      expect(find.text('Assign characters'), findsOneWidget);
    });

    testWidgets('un jugador no ve el aviso', (tester) async {
      await pumpRealApp(
        tester,
        location: '/campaigns/c9/general',
        fakes: AppFakes(
          campaigns: FakeCampaignsRepository(
            campaigns: [makeCampaign(id: 'c9', myRole: CampaignRole.player)],
          ),
          characters: FakeCharactersRepository(
            characters: [importedCharacterJson('i1', 'Guerrera')],
          ),
        ),
      );

      expect(find.byKey(const Key('unassigned-characters-banner')), findsNothing);
    });
  });
}
