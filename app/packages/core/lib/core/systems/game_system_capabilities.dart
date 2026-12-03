import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../features/dice/domain/dice_expression.dart';
import '../../features/items/data/models.dart' show CharacterItem;
import '../characters/rest_models.dart';
import '../theme/icons.dart';
import 'binding_text.dart';
import 'party_meter.dart';
import 'rest_option.dart';
import 'roll_context.dart';
import 'roll_types.dart';
import 'shop_preset.dart';
import 'system_terms.dart';

export 'binding_text.dart';
export 'party_meter.dart';
export 'rest_option.dart';
export 'roll_context.dart';
export 'roll_types.dart';
export 'shop_preset.dart';
export 'system_terms.dart';

mixin GameSystemCapabilities {
  List<RollOutcome> get rollOutcomes;

  RollOutcome? rollOutcome(DiceResult result, RollContext context);

  List<RollBadge> rollBadges(DiceResult result, RollContext context);

  String rollBadgeLabel(RollBadgeData badge);

  bool get supportsAdvantage;

  List<int> get quickDice;

  DiceSyntax get diceSyntax;

  ProviderListenable<Map<String, PartyMeter>>? partyMeters(String campaignId);

  String formatMeterChange(int before, int after, int max);

  List<RestOption> get restOptions;

  String describeRest(PendingRest rest);

  bool get usesMoney;

  String bindingLabel(BindingText text, {int count = 0, int max = 0});

  String? itemLock(CharacterItem item);

  String itemCategoryLabel(String category, {bool plural = false});

  AppIcons itemCategoryIcon(String? category, {String? subcategory});

  List<ShopPreset> get shopPresets;

  List<ShopCatalogFilter> get shopCatalogFilters;

  Widget appearanceSample(BuildContext context);

  String bodyFontSample(BuildContext context);

  String contentTypeLabel(String type, int count);

  List<String> get contentTypeOrder;

  GameMasterTerm gameMasterTerm(BuildContext context);

  CurrencyTerm currencyTerm(BuildContext context);

  AccentColorTexts? accentColorTexts(BuildContext context);
}
