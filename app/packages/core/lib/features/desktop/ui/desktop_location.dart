import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import '../../characters/data/characters_controller.dart';
import '../../lore/data/lore_controllers.dart';
import '../../maps/data/maps_controllers.dart';

/// The place of the sidebar a location belongs to: what it highlights.
enum DesktopPlace {
  campaigns,
  compendium,
  dice,
  library,
  profile,
  role,
  table,
  characters,
  lore,
  maps,
  sessions,
  journal,
  members,
  shops,
  documents,
  content,
  settings,
  none,
}

/// The sidebar place of [section].
DesktopPlace placeOfSection(CampaignSection section) => switch (section) {
  CampaignSection.characters => DesktopPlace.characters,
  CampaignSection.lore => DesktopPlace.lore,
  CampaignSection.maps => DesktopPlace.maps,
  CampaignSection.sessions => DesktopPlace.sessions,
  CampaignSection.journal => DesktopPlace.journal,
  CampaignSection.members => DesktopPlace.members,
  CampaignSection.shops => DesktopPlace.shops,
  CampaignSection.library => DesktopPlace.documents,
  CampaignSection.content => DesktopPlace.content,
  CampaignSection.settings => DesktopPlace.settings,
};

/// What a tab at a location is: its icon, its words while the names load,
/// the sidebar place it belongs to, and what to look up for a better name.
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
  });

  final AppIcons icon;
  final String label;
  final DesktopPlace place;
  final String? campaignId;

  /// Named after this map, entry or character once loaded.
  final String? mapId;
  final String? loreEntryId;
  final String? characterId;

  /// Named after the campaign once loaded.
  final bool campaignName;
}

/// Reads [location] ("/campaigns/c1/maps/m1") as a tab.
DesktopLocation describeLocation(String location) {
  final s = Uri.parse(location).pathSegments.where((p) => p.isNotEmpty).toList();
  if (s.isEmpty) return const DesktopLocation(AppIcons.castle, 'Campañas', DesktopPlace.campaigns);
  String? at(int i) => i < s.length ? s[i] : null;
  switch (s.first) {
    case 'compendium':
      return const DesktopLocation(AppIcons.book, 'Compendio', DesktopPlace.compendium);
    case 'dice':
      return const DesktopLocation(AppIcons.d20, 'Dados', DesktopPlace.dice);
    case 'library':
      return s.length > 1
          ? const DesktopLocation(AppIcons.scroll, 'Documento', DesktopPlace.library)
          : const DesktopLocation(AppIcons.scroll, 'Biblioteca', DesktopPlace.library);
    case 'profile':
      return const DesktopLocation(AppIcons.hood, 'Perfil', DesktopPlace.profile);
    case 'settings':
      return const DesktopLocation(AppIcons.sparkles, 'Personalización', DesktopPlace.profile);
    case 'attributions':
      return const DesktopLocation(AppIcons.seal, 'Atribuciones', DesktopPlace.profile);
    case 'admin':
      return at(1) == 'content'
          ? const DesktopLocation(AppIcons.anvil, 'Contenido', DesktopPlace.profile)
          : const DesktopLocation(AppIcons.users, 'Usuarios', DesktopPlace.profile);
    case 'characters':
      return DesktopLocation(
        AppIcons.hood,
        'Personaje',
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
            'Campaña',
            DesktopPlace.none,
            campaignId: id,
            campaignName: true,
          );
        case 'general':
          final section = CampaignSection.values.where((c) => c.path == s[3]).firstOrNull;
          if (section == null) return of(AppIcons.castle, 'Campaña', DesktopPlace.none);
          return of(
            section.icon,
            section == CampaignSection.library ? 'Documentos' : section.label,
            placeOfSection(section),
          );
        case 'table':
          return of(AppIcons.screen, 'Mesa', DesktopPlace.table);
        case 'dm':
          return of(AppIcons.crown, 'Mesa del DM', DesktopPlace.role);
        case 'player':
          return of(AppIcons.hood, 'Mi sesión', DesktopPlace.role);
        case 'encounter':
          return of(AppIcons.sword, 'Combate', DesktopPlace.role);
        case 'change-requests':
          return of(AppIcons.seal, 'Por aprobar', DesktopPlace.role);
        case 'characters':
          return at(3) == 'new'
              ? of(AppIcons.hood, 'Nuevo personaje', DesktopPlace.characters)
              : of(AppIcons.hood, 'Personajes', DesktopPlace.characters);
        case 'maps':
          // The map opens on the table (the DM's, on a computer).
          return DesktopLocation(
            AppIcons.map,
            'Mapa',
            DesktopPlace.table,
            campaignId: id,
            mapId: at(3),
          );
        case 'lore':
          if (at(3) == null || at(3) == 'new') {
            return of(AppIcons.book, 'Nueva entrada', DesktopPlace.lore);
          }
          return DesktopLocation(
            AppIcons.book,
            'Entrada',
            DesktopPlace.lore,
            campaignId: id,
            loreEntryId: at(3),
          );
        case 'sessions':
          return at(3) == 'new'
              ? of(AppIcons.calendar, 'Nueva sesión', DesktopPlace.sessions)
              : at(4) == 'summary'
              ? of(AppIcons.quill, 'Diario', DesktopPlace.journal)
              : of(AppIcons.calendar, 'Sesión', DesktopPlace.sessions);
        case 'shops':
          return of(AppIcons.coins, 'Tienda', DesktopPlace.shops);
        case 'transactions':
          return of(AppIcons.coins, 'Transacciones', DesktopPlace.shops);
        case 'library':
          return of(AppIcons.scroll, 'Documentos', DesktopPlace.documents);
        case 'compendium':
          return of(AppIcons.book, 'Compendio', DesktopPlace.compendium);
        case 'content-setup':
          return of(AppIcons.anvil, 'Contenido', DesktopPlace.content);
        case 'assign-characters':
          return of(AppIcons.users, 'Asignar personajes', DesktopPlace.characters);
      }
  }
  return const DesktopLocation(AppIcons.compass, 'OpenTRPG', DesktopPlace.none);
}

/// The words of a tab at [location]: the name of its map, entry, character or
/// campaign once loaded, its kind of page until then.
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
  if (where.campaignName && where.campaignId != null) {
    return ref.watch(campaignDetailControllerProvider(where.campaignId!)).value?.name ??
        where.label;
  }
  return where.label;
}

/// The icon of a location, as tabs and the sidebar draw it.
class DesktopLocationIcon extends StatelessWidget {
  const DesktopLocationIcon(this.where, {super.key, this.size = 18, this.color});

  final DesktopLocation where;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => AppIcon(where.icon, size: size, color: color);
}
