import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../../l10n/core_l10n.dart';
import '../../../l10n/device_locale.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import '../../characters/data/characters_controller.dart';
import '../../lore/data/lore_controllers.dart';
import '../../maps/data/maps_controllers.dart';
import 'desktop_place.dart';

export 'desktop_place.dart';

@immutable
class DesktopLocation {
  const DesktopLocation(
    this.icon,
    this.label,
    this.place, {
    this.campaignId,
    this.mapId,
    this.loreEntryId,
    this.characterId,
    this.campaignName = false,
    this.playerLabel,
  });

  final AppIcons icon;
  final String label;
  final DesktopPlace place;
  final String? campaignId;

  final String? mapId;
  final String? loreEntryId;
  final String? characterId;

  final bool campaignName;

  final String? playerLabel;
}

DesktopLocation describeLocation(
  String location,
  String Function(String campaignId) gm, [
  CoreLocalizations? l10n,
]) {
  final l = l10n ?? lookupCoreLocalizations(deviceLocale());
  final s = Uri.parse(location).pathSegments.where((p) => p.isNotEmpty).toList();
  if (s.isEmpty) {
    return DesktopLocation(AppIcons.castle, l.desktopLocationCampaigns, DesktopPlace.campaigns);
  }
  String? at(int i) => i < s.length ? s[i] : null;
  switch (s.first) {
    case 'compendium':
      return DesktopLocation(AppIcons.book, l.desktopLocationCompendium, DesktopPlace.compendium);
    case 'dice':
      return DesktopLocation(AppIcons.dice, l.desktopLocationDice, DesktopPlace.dice);
    case 'library':
      return s.length > 1
          ? DesktopLocation(AppIcons.scroll, l.desktopLocationDocument, DesktopPlace.library)
          : DesktopLocation(AppIcons.scroll, l.desktopLocationLibrary, DesktopPlace.library);
    case 'profile':
      return DesktopLocation(AppIcons.hood, l.desktopLocationProfile, DesktopPlace.profile);
    case 'settings':
      return DesktopLocation(
        AppIcons.sparkles,
        l.desktopLocationCustomization,
        DesktopPlace.profile,
      );
    case 'attributions':
      return DesktopLocation(AppIcons.seal, l.desktopLocationAttributions, DesktopPlace.profile);
    case 'admin':
      return at(1) == 'content'
          ? DesktopLocation(AppIcons.anvil, l.desktopLocationPacks, DesktopPlace.profile)
          : DesktopLocation(AppIcons.users, l.desktopLocationUsers, DesktopPlace.profile);
    case 'characters':
      return DesktopLocation(
        AppIcons.hood,
        l.desktopLocationCharacter,
        DesktopPlace.characters,
        characterId: at(1),
      );
    case 'campaigns' when s.length >= 2:
      final id = s[1];
      DesktopLocation of(AppIcons icon, String label, DesktopPlace place) =>
          DesktopLocation(icon, label, place, campaignId: id);
      switch (at(2)) {
        case null || 'general' when s.length <= 3:
          return DesktopLocation(
            AppIcons.castle,
            l.desktopLocationCampaign,
            DesktopPlace.none,
            campaignId: id,
            campaignName: true,
          );
        case 'general':
          final section = CampaignSection.values.where((c) => c.path == s[3]).firstOrNull;
          if (section == null) {
            return of(AppIcons.castle, l.desktopLocationCampaign, DesktopPlace.none);
          }
          return of(section.icon, section.labelIn(l), placeOfSection(section));
        case 'table':
          return of(AppIcons.screen, l.desktopLocationCombatAndMap, DesktopPlace.table);
        case 'dm':
          return of(AppIcons.crown, l.desktopLocationDmTable(gm(id)), DesktopPlace.role);
        case 'player':
          return of(AppIcons.hood, l.desktopLocationMySession, DesktopPlace.role);
        case 'encounter':
          return of(AppIcons.sword, l.desktopLocationCombat, DesktopPlace.role);
        case 'change-requests':
          return DesktopLocation(
            AppIcons.seal,
            l.desktopLocationToApprove,
            DesktopPlace.role,
            campaignId: id,
            playerLabel: l.desktopLocationChangeRequests,
          );
        case 'characters':
          return at(3) == 'new'
              ? of(AppIcons.hood, l.desktopLocationNewCharacter, DesktopPlace.characters)
              : of(AppIcons.hood, l.desktopLocationCharacters, DesktopPlace.characters);
        case 'maps':
          return DesktopLocation(
            AppIcons.map,
            l.desktopLocationMap,
            DesktopPlace.maps,
            campaignId: id,
            mapId: at(3),
          );
        case 'lore':
          if (at(3) == null || at(3) == 'new') {
            return of(AppIcons.book, l.desktopLocationNewEntry, DesktopPlace.lore);
          }
          return DesktopLocation(
            AppIcons.book,
            l.desktopLocationEntry,
            DesktopPlace.lore,
            campaignId: id,
            loreEntryId: at(3),
          );
        case 'sessions':
          return at(3) == 'new'
              ? of(AppIcons.calendar, l.desktopLocationNewSession, DesktopPlace.sessions)
              : at(4) == 'summary'
              ? of(AppIcons.quill, l.desktopLocationJournal, DesktopPlace.journal)
              : of(AppIcons.calendar, l.desktopLocationSession, DesktopPlace.sessions);
        case 'shops':
          return of(AppIcons.coins, l.desktopLocationShop, DesktopPlace.shops);
        case 'transactions':
          return of(AppIcons.coins, l.desktopLocationTransactions, DesktopPlace.shops);
        case 'library':
          return of(AppIcons.scroll, l.desktopLocationLibrary, DesktopPlace.library);
        case 'compendium':
          return of(AppIcons.book, l.desktopLocationCompendium, DesktopPlace.compendium);
        case 'content-setup':
          return of(AppIcons.anvil, l.desktopLocationPacks, DesktopPlace.settings);
        case 'assign-characters':
          return of(AppIcons.users, l.desktopLocationAssignCharacters, DesktopPlace.characters);
      }
  }
  return DesktopLocation(AppIcons.compass, l.desktopLocationApp, DesktopPlace.none);
}

String desktopLocationLabel(WidgetRef ref, DesktopLocation where) {
  if (where.mapId case final id?) {
    return ref.watch(mapDetailControllerProvider(id)).value?.name ?? where.label;
  }
  if (where.loreEntryId case final id?) {
    final title = ref.watch(loreEntryControllerProvider(id)).value?.title;
    return title == null || title.isEmpty ? where.label : title;
  }
  if (where.characterId case final id?) {
    return ref.watch(characterControllerProvider(id)).value?.name ?? where.label;
  }
  if ((where.playerLabel, where.campaignId) case (final player?, final id?)) {
    final role = ref.watch(campaignDetailControllerProvider(id)).value?.myRole;
    return role == null || role.isAtLeastDm ? where.label : player;
  }
  if (where.campaignName && where.campaignId != null) {
    return ref.watch(campaignDetailControllerProvider(where.campaignId!)).value?.name ??
        where.label;
  }
  return where.label;
}

class DesktopLocationIcon extends StatelessWidget {
  const DesktopLocationIcon(this.where, {super.key, this.size = 18, this.color});

  final DesktopLocation where;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => AppIcon(where.icon, size: size, color: color);
}
