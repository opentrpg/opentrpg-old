import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/session/ui/character_picker.dart';
import 'package:opentrpg_core/l10n/core_l10n.dart';
import 'package:opentrpg_dnd5e/encounter/ui/group_dialog.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_l10n.dart';
import 'package:opentrpg_dnd5e/session/data/party_repository.dart';

import 'helpers/party_fakes.dart';

Future<void> _open(WidgetTester tester, Future<Object?> Function(BuildContext) open) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        partyRepositoryProvider.overrideWithValue(
          FakePartyRepository(
            members: [
              makePartyMember(),
              makePartyMember(id: 'npc1', name: 'Guardia', ownerUserId: null, classIndex: 'rogue'),
            ],
          ),
        ),
      ],
      child: MaterialApp(
        localizationsDelegates: [Dnd5eLocalizations.delegate, ...coreLocalizationsDelegates],
        home: Builder(
          builder: (context) =>
              TextButton(onPressed: () => open(context), child: const Text('open')),
        ),
      ),
    ),
  );
  await tester.tap(find.text('open'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('the character picker shows class and level under each name', (tester) async {
    await _open(
      tester,
      (context) => pickCharacters(
        context,
        title: 'Give to…',
        confirmLabel: 'Give',
        characters: const [
          (id: 'ch1', name: 'Thorin', detail: 'Fighter 3'),
          (id: 'ch2', name: 'Elara', detail: ''),
        ],
      ),
    );

    expect(
      find.descendant(
        of: find.byKey(const Key('pick-character-ch1')),
        matching: find.text('Fighter 3'),
      ),
      findsOneWidget,
    );
    expect(find.text('Elara'), findsOneWidget);
  });

  testWidgets('adding the party to a fight shows class and level for players and NPCs', (
    tester,
  ) async {
    await _open(tester, (context) => pickGroup(context, campaignId: 'c1', inFight: const {}));
    expect(find.text('Player · Fighter 3'), findsOneWidget);
    expect(find.text('NPC · Rogue 3'), findsOneWidget);
  });
}
