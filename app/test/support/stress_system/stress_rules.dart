import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/dice/domain/dice_expression.dart';

import 'stress_track.dart';

const stressSuccess = RollOutcome(key: 'success', tone: RollTone.success, label: 'Success');

int stressSuccesses(DiceResult result) => [
  for (final piece in result.pieces)
    for (final die in piece.dice)
      if (die.kept && die.sides == 6 && die.value >= 5) die,
].length;

mixin StressRules on GameSystemUi {
  @override
  List<RollOutcome> get rollOutcomes => const [stressSuccess];

  @override
  RollOutcome? rollOutcome(DiceResult result, RollContext context) =>
      stressSuccesses(result) > 0 ? stressSuccess : null;

  @override
  List<RollBadge> rollBadges(DiceResult result, RollContext context) {
    final values = {'count': stressSuccesses(result)};
    return [
      RollBadge(
        key: 'successes',
        label: rollBadgeLabel((key: 'successes', values: values)),
        values: values,
      ),
    ];
  }

  @override
  String rollBadgeLabel(RollBadgeData badge) =>
      badge.key == 'successes' ? 'Successes: ${badge.values['count'] ?? 0}' : '';

  @override
  bool get supportsAdvantage => false;

  @override
  List<int> get quickDice => const [6];

  @override
  DiceSyntax get diceSyntax => const DiceSyntax.plain();

  @override
  ProviderListenable<Map<String, PartyMeter>> partyMeters(String campaignId) =>
      campaignCharactersControllerProvider(campaignId).select(
        (characters) => {
          for (final c in characters.value ?? const <CharacterSummary>[])
            c.id: PartyMeter(
              name: c.name,
              current: stressOf(c.raw),
              max: stressMax,
              higherIsBetter: false,
            ),
        },
      );

  @override
  String formatMeterChange(int before, int after, int max) => 'stress $before → $after / $max';

  @override
  List<RestOption> get restOptions => const [];

  @override
  String describeRest(PendingRest rest) => rest.kind;

  @override
  bool get usesMoney => false;

  @override
  String bindingLabel(BindingText text, {int count = 0, int max = 0}) => '';

  @override
  String itemCategoryLabel(String category, {bool plural = false}) =>
      category == 'gear' ? 'Gear' : category;

  @override
  List<String> get itemCategories => const ['gear'];

  @override
  bool get hasMagicItems => false;

  @override
  List<ShopPreset> get shopPresets => const [];

  @override
  List<ShopCatalogFilter> get shopCatalogFilters => const [];

  @override
  Widget appearanceSample(BuildContext context) => const Card(
    key: Key('stress-sample'),
    child: Padding(padding: EdgeInsets.all(16), child: Text('Sample card')),
  );

  @override
  String bodyFontSample(BuildContext context) => 'Roll 3d6: two successes.';

  @override
  String contentTypeLabel(String type, int count) => '$type: $count';

  @override
  List<String> get contentTypeOrder => const [];

  @override
  GameMasterTerm gameMasterTerm(BuildContext context) =>
      const GameMasterTerm(name: 'Supervisor', short: 'Sup.');

  @override
  CurrencyTerm currencyTerm(BuildContext context) =>
      const CurrencyTerm(noun: 'scrip', capitalized: 'Scrip');

  @override
  AccentColorTexts? accentColorTexts(BuildContext context) => null;

  @override
  String? changeRequestTypeLabel(BuildContext context, String apiValue) => null;
}
