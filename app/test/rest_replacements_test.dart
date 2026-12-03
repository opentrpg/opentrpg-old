import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_dnd5e/characters/domain/rest_descriptions.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';
import 'package:opentrpg_dnd5e/characters/ui/level_up/level_up_selection_text.dart';
import 'package:opentrpg_dnd5e/l10n/dnd5e_localizations.dart';

import 'helpers/app_pump.dart';
import 'helpers/character_fakes.dart';
import 'helpers/fakes.dart';
import 'rest_replacements_fixtures.dart';
import 'rest_requests_fixtures.dart';

void main() {
  final l = lookupDnd5eLocalizations(const Locale('en'));

  test('a plan choice reads its replace policy and says when it applies', () {
    final choice = LevelUpChoice.fromJson(atLevelsChoiceJson);
    expect(choice.replace!.policy, ChoiceReplace.atLevels);
    expect(choice.replace!.levels, [4]);
    expect(replacePolicyText(l, choice.replace!), 'You can replace one at class levels 4.');
    final onRest = LevelUpChoice.fromJson(
      (restReplacementsJson['choices'] as List).single as Map<String, dynamic>,
    );
    expect(
      replacePolicyText(l, onRest.replace!),
      'You can replace up to 2 after each short rest the DM approves.',
    );
    expect(LevelUpChoice.fromJson({...atLevelsChoiceJson, 'replace': null}).replace, isNull);
  });

  test('the pending rest describes its replacements', () {
    final rest = PendingRest.fromJson(pendingRestWithReplacementJson);
    expect(describeDnd5eRest(l, rest), 'short rest; replaces Seña C, Seña E with Seña D, Seña F');
  });

  testWidgets('the short rest request sends the chosen replacement', (tester) async {
    final characters = ReplacementsCharactersRepository(
      characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
    );
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/player',
      fakes: AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        characters: characters,
      ),
    );
    await tapKeyAndSettle(tester, 'player-subview-detail');
    await tapKeyAndSettle(tester, 'rest-request-short');
    expect(characters.replacementKinds, ['short']);
    expect(find.text('REPLACEMENTS'), findsOneWidget);
    expect(find.byKey(const Key('rest-replace-new-senas-descanso-0')), findsNothing);
    expect(find.byKey(const Key('rest-replace-old-senas-descanso-1')), findsOneWidget);

    await tapKeyAndSettle(tester, 'rest-replace-old-senas-descanso-0');
    await tapAndSettle(tester, find.text('Seña C').last);
    await tapKeyAndSettle(tester, 'rest-replace-new-senas-descanso-0');
    await tapAndSettle(tester, find.text('Seña D').last);
    await tapKeyAndSettle(tester, 'rest-replace-old-senas-descanso-1');
    await tapAndSettle(tester, find.text('Seña E').last);
    await tapKeyAndSettle(tester, 'rest-replace-new-senas-descanso-1');
    await tapAndSettle(tester, find.text('Seña F').last);
    await tapKeyAndSettle(tester, 'rest-request-short-confirm');

    expect(characters.payloads.single['replacements'], [
      {
        'key': 'senas-descanso',
        'selected': ['politica-ejemplo-sena-d', 'politica-ejemplo-sena-f'],
        'replaced': ['politica-ejemplo-sena-c', 'politica-ejemplo-sena-e'],
      },
    ]);
  });

  testWidgets('a long rest without replacements keeps the confirmation dialog', (tester) async {
    final characters = ReplacementsCharactersRepository(
      characters: [makeCharacterJson(status: 'Active', combat: makeCombatJson())],
    );
    await pumpRealApp(
      tester,
      location: '/campaigns/c1/player',
      fakes: AppFakes(
        campaigns: FakeCampaignsRepository(campaigns: [makeCampaign(myRole: CampaignRole.player)]),
        characters: characters,
      ),
    );
    await tapKeyAndSettle(tester, 'player-subview-detail');
    await tapKeyAndSettle(tester, 'rest-request-long');
    expect(characters.replacementKinds, ['long']);
    expect(find.byKey(const Key('rest-request-sheet')), findsNothing);
    expect(find.text('Request a long rest'), findsOneWidget);
  });
}
