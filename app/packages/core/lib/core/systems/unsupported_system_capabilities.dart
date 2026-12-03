import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../features/dice/domain/dice_expression.dart';
import '../../features/items/data/models.dart' show CharacterItem;
import '../characters/rest_models.dart';
import '../theme/icons.dart';
import '../../l10n/core_l10n.dart';
import 'game_system_ui.dart';

mixin UnsupportedSystemCapabilities on GameSystemUi {
  @override
  String? itemLock(CharacterItem item) => null;

  @override
  List<RollOutcome> get rollOutcomes => const [];

  @override
  RollOutcome? rollOutcome(DiceResult result, RollContext context) => null;

  @override
  List<RollBadge> rollBadges(DiceResult result, RollContext context) => const [];

  @override
  String rollBadgeLabel(RollBadgeData badge) => '';

  @override
  bool get supportsAdvantage => false;

  @override
  List<int> get quickDice => const [4, 6, 8, 10, 12, 20, 100];

  @override
  DiceSyntax get diceSyntax => const DiceSyntax.plain();

  @override
  ProviderListenable<Map<String, PartyMeter>>? partyMeters(String campaignId) => null;

  @override
  String formatMeterChange(int before, int after, int max) => '$before → $after / $max';

  @override
  List<RestOption> get restOptions => const [];

  @override
  String describeRest(PendingRest rest) => rest.kind;

  @override
  bool get usesMoney => false;

  @override
  String bindingLabel(BindingText text, {int count = 0, int max = 0}) => '';

  @override
  String itemCategoryLabel(String category, {bool plural = false}) => category;

  @override
  AppIcons itemCategoryIcon(String? category, {String? subcategory}) => AppIcons.itemOther;

  @override
  List<ShopPreset> get shopPresets => const [];

  @override
  List<ShopCatalogFilter> get shopCatalogFilters => const [];

  @override
  Widget appearanceSample(BuildContext context) => const SizedBox.shrink();

  @override
  String bodyFontSample(BuildContext context) => context.l10n.appearanceBodyFontSampleGeneric;

  @override
  String contentTypeLabel(String type, int count) => '';

  @override
  List<String> get contentTypeOrder => const [];

  @override
  GameMasterTerm gameMasterTerm(BuildContext context) => GameMasterTerm(
    name: context.l10n.systemTermGameMaster,
    short: context.l10n.systemTermGameMasterShort,
  );

  @override
  CurrencyTerm currencyTerm(BuildContext context) => CurrencyTerm(
    noun: context.l10n.systemTermCurrency,
    capitalized: context.l10n.systemTermCurrencyCapitalized,
  );

  @override
  AccentColorTexts? accentColorTexts(BuildContext context) => null;
}
