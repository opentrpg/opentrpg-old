import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';
import 'package:opentrpg_core/l10n/device_locale.dart';
import 'package:opentrpg_core/core/theme/icons.dart';

import 'catalog/data/catalog_controllers.dart' show attributionTextProvider;
import 'catalog/ui/compendium_tabs.dart';
import 'dnd5e_routes.dart';
import 'dnd5e_ui_campaign.dart';
import 'dnd5e_ui_capabilities.dart';
import 'dnd5e_ui_items.dart';
import 'dnd5e_ui_play.dart';
import 'dnd5e_ui_rolls.dart';
import 'dnd5e_ui_sheet.dart';
import 'l10n/dnd5e_l10n.dart';


export 'dnd5e_ui_campaign.dart';
export 'dnd5e_ui_capabilities.dart';
export 'dnd5e_ui_items.dart';
export 'dnd5e_ui_play.dart';
export 'dnd5e_ui_rolls.dart';
export 'dnd5e_ui_sheet.dart';

String get dnd5eSrdAttribution => lookupDnd5eLocalizations(deviceLocale()).dnd5eAttributionText;

class Dnd5eUi extends GameSystemUi
    with
        Dnd5eSheetUi,
        Dnd5eItemsUi,
        Dnd5eCampaignUi,
        Dnd5ePlayUi,
        Dnd5eRollsUi,
        Dnd5eCapabilitiesUi {
  const Dnd5eUi();

  static const maxItemSearchIndexes = dnd5eMaxItemSearchIndexes;

  @override
  String get id => 'dnd5e';

  @override
  String get name => 'Dungeons & Dragons 5e';

  @override
  List<SystemAttribution> get attributions {
    final l = lookupDnd5eLocalizations(deviceLocale());
    return [
      SystemAttribution(
        id: 'srd',
        ruleset: 'SRD 5.1',
        text: l.dnd5eAttributionText,
        serverText: attributionTextProvider,
        licenseId: 'cc-by-4',
        licenseTitle: l.dnd5eAttributionLicenseTitle,
        licenseAsset: 'assets/licenses/CC-BY-4.0.txt',
      ),
    ];
  }

  @override
  List<RouteBase> routes(GlobalKey<NavigatorState> rootNavigatorKey) =>
      dnd5eRoutes(rootNavigatorKey);

  @override
  Future<void> openCreationWizard(BuildContext context, String campaignId, {String? ownerUserId}) =>
      context.push(Dnd5eRoutes.characterWizard(campaignId, ownerUserId: ownerUserId));

  @override
  List<CompendiumTab> compendiumTabs() {
    final l = lookupDnd5eLocalizations(deviceLocale());
    return [
      CompendiumTab(
        id: 'spells',
        icon: AppIcons.spellbook,
        label: l.dnd5eCompendiumTabSpells,
        builder: (_) => const CompendiumSpellsTab(),
      ),
      CompendiumTab(
        id: 'items',
        icon: AppIcons.treasure,
        label: l.dnd5eCompendiumTabItems,
        builder: (_) => const CompendiumItemsTab(),
      ),
      CompendiumTab(
        id: 'classes',
        icon: AppIcons.crown,
        label: l.dnd5eCompendiumTabClasses,
        builder: (_) => const CompendiumClassesTab(),
      ),
      CompendiumTab(
        id: 'races',
        icon: AppIcons.users,
        label: l.dnd5eCompendiumTabRaces,
        builder: (_) => const CompendiumRacesTab(),
      ),
      CompendiumTab(
        id: 'beasts',
        icon: AppIcons.skull,
        label: l.dnd5eCompendiumTabBeasts,
        builder: (_) => const CompendiumBeastsTab(),
      ),
      CompendiumTab(
        id: 'conditions',
        icon: AppIcons.conditionStunned,
        label: l.dnd5eCompendiumTabConditions,
        builder: (_) => const CompendiumConditionsTab(),
      ),
      CompendiumTab(
        id: 'rules',
        icon: AppIcons.book,
        label: l.dnd5eCompendiumTabRules,
        builder: (_) => const CompendiumRulesTab(),
      ),
      CompendiumTab(
        id: 'tables',
        icon: AppIcons.dice,
        label: l.dnd5eCompendiumTabTables,
        builder: (_) => const CompendiumTablesTab(),
      ),
    ];
  }
}
