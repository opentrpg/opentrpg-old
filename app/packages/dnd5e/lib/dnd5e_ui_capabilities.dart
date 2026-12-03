import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:opentrpg_core/core/characters/rest_models.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';

import 'catalog/domain/content_types.dart';
import 'characters/domain/dnd5e_change_request_types.dart';
import 'characters/domain/rest_descriptions.dart';
import 'items/item_categories.dart' as categories;
import 'items/shop_presets.dart';
import 'l10n/dnd5e_l10n.dart';
import 'session/party_controller.dart';
import 'session/party_models.dart';
import 'ui/appearance_sample.dart';

Dnd5eLocalizations get _l => lookupDnd5eLocalizations(deviceLocale());

mixin Dnd5eCapabilitiesUi on GameSystemUi {
  @override
  ProviderListenable<Map<String, PartyMeter>> partyMeters(String campaignId) =>
      partyControllerProvider(campaignId).select(
        (party) => {
          for (final m in party.value ?? const <PartyMember>[])
            m.id: PartyMeter(
              name: m.name,
              current: m.hitPointsCurrent,
              max: m.hitPointsMax,
              higherIsBetter: true,
            ),
        },
      );

  @override
  String formatMeterChange(int before, int after, int max) {
    final delta = after - before;
    return _l.dmFeedHitPoints(before, after, max, '${delta > 0 ? '+' : '−'}${delta.abs()}');
  }

  @override
  List<RestOption> get restOptions => dnd5eRestOptions(_l);

  @override
  String describeRest(PendingRest rest) => describeDnd5eRest(_l, rest);

  @override
  bool get usesMoney => true;

  @override
  String bindingLabel(BindingText text, {int count = 0, int max = 0}) {
    final l = _l;
    return switch (text) {
      BindingText.summary => l.inventoryAttuned(count, max),
      BindingText.chip => l.inventoryChipAttuned,
      BindingText.bind => l.inventoryMenuAttune,
      BindingText.unbind => l.inventoryMenuUnattune,
      BindingText.unbound => l.inventoryAttunementRemoved,
      BindingText.cannotSell => l.sellAttuned,
    };
  }

  @override
  String itemCategoryLabel(String category, {bool plural = false}) => plural
      ? categories.itemCategoryPlurals(_l)[category] ?? category
      : categories.itemCategoryLabel(category, _l);

  @override
  List<String> get itemCategories => [
    for (final category in categories.itemCategoryPlurals(_l).keys)
      if (category != 'MagicItem') category,
  ];

  @override
  bool get hasMagicItems => true;

  @override
  List<ShopPreset> get shopPresets => dnd5eShopPresets(_l);

  @override
  List<ShopCatalogFilter> get shopCatalogFilters => dnd5eShopCatalogFilters(_l);

  @override
  Widget appearanceSample(BuildContext context) => const Dnd5eAppearanceSample();

  @override
  String bodyFontSample(BuildContext context) => context.l5e.appearanceBodyFontSample;

  @override
  String contentTypeLabel(String type, int count) => dnd5eContentTypeLabel(_l, type, count);

  @override
  List<String> get contentTypeOrder => dnd5eContentTypeOrder;

  @override
  GameMasterTerm gameMasterTerm(BuildContext context) =>
      GameMasterTerm(name: context.l5e.gameMasterName, short: context.l5e.gameMasterShort);

  @override
  CurrencyTerm currencyTerm(BuildContext context) =>
      CurrencyTerm(noun: context.l5e.currencyNoun, capitalized: context.l5e.currencyCapitalized);

  @override
  AccentColorTexts accentColorTexts(BuildContext context) => AccentColorTexts(
    title: context.l5e.appearanceClassColors,
    hint: context.l5e.appearanceClassColorsHint,
    hintWithPalette: context.l5e.appearanceClassColorsHintPalette,
  );

  @override
  String? changeRequestTypeLabel(BuildContext context, String apiValue) =>
      dnd5eChangeRequestTypeLabel(context.l5e, apiValue);
}
