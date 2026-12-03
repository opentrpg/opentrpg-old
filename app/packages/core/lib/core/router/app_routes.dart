import '../../features/campaigns/ui/general/campaign_section_page.dart';

abstract final class AppRoutes {
  static const splash = '/splash';
  static const server = '/server';
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const home = '/';
  static const adminUsers = '/admin/users';
  static const adminContent = '/admin/content';
  static const attributions = '/attributions';
  static const appearance = '/settings/appearance';
  static const alertSettings = '/settings/alerts';
  static const alertPermission = '/alerts/permission';
  static const campaignDetail = '/campaigns/:id';
  static const campaignGeneral = '/campaigns/:id/general';
  static const campaignDm = '/campaigns/:id/dm';
  static const campaignPlayer = '/campaigns/:id/player';
  static const campaignCharacters = '/campaigns/:id/characters';
  static const campaignChangeRequests = '/campaigns/:id/change-requests';
  static const campaignShop = '/campaigns/:id/shops/:shopId';
  static const campaignTransactions = '/campaigns/:id/transactions';
  static const characterDetail = '/characters/:id';
  static const characterEditor = '/characters/:id/edit';
  static const campaignLoreNew = '/campaigns/:id/lore/new';
  static const campaignLoreEntry = '/campaigns/:id/lore/:entryId';
  static const campaignLoreEdit = '/campaigns/:id/lore/:entryId/edit';
  static const campaignMap = '/campaigns/:id/maps/:mapId';
  static const campaignTablePath = '/campaigns/:id/table';
  static const campaignSessionNew = '/campaigns/:id/sessions/new';
  static const campaignSession = '/campaigns/:id/sessions/:sessionId';
  static const campaignSessionEdit = '/campaigns/:id/sessions/:sessionId/edit';
  static const campaignSessionSummary = '/campaigns/:id/sessions/:sessionId/summary';
  static const campaignLibrary = '/campaigns/:id/library';
  static const campaignCompendiumPath = '/campaigns/:id/compendium';
  static const campaignContentSetupPath = '/campaigns/:id/content-setup';
  static const assignCharactersPath = '/campaigns/:id/assign-characters';
  static const library = '/library';
  static const libraryViewer = '/library/:docId/view';
  static const compendium = '/compendium';
  static const dice = '/dice';
  static const profile = '/profile';

  static String campaignCompendium(String id) => '/campaigns/$id/compendium';

  static String campaignContentSetup(String id) => '/campaigns/$id/content-setup';

  static String assignCharacters(String id) => '/campaigns/$id/assign-characters';

  static String campaign(String id) => '/campaigns/$id';

  static String campaignGeneralView(String id) => '/campaigns/$id/general';

  static String campaignCharactersView(String id) => '/campaigns/$id/characters';

  static String campaignDmView(String id) => '/campaigns/$id/dm';

  static String campaignPlayerView(String id) => '/campaigns/$id/player';

  static String campaignSection(String id, CampaignSection section) =>
      section == CampaignSection.characters
      ? campaignCharactersView(id)
      : '/campaigns/$id/general/${section.path}';

  static String changeRequests(String id) => '/campaigns/$id/change-requests';

  static String shop(String campaignId, String shopId, {String? characterId}) =>
      '/campaigns/$campaignId/shops/$shopId${characterId == null ? '' : '?character=$characterId'}';

  static String transactions(String campaignId) => '/campaigns/$campaignId/transactions';

  static String loreEntry(String campaignId, String entryId) =>
      '/campaigns/$campaignId/lore/$entryId';

  static String loreNew(String campaignId, {String? parentId}) =>
      '/campaigns/$campaignId/lore/new${parentId == null ? '' : '?parentId=$parentId'}';

  static String loreEdit(String campaignId, String entryId) =>
      '/campaigns/$campaignId/lore/$entryId/edit';

  static String session(String campaignId, String sessionId) =>
      '/campaigns/$campaignId/sessions/$sessionId';

  static String sessionNew(String campaignId) => '/campaigns/$campaignId/sessions/new';

  static String sessionEdit(String campaignId, String sessionId) =>
      '/campaigns/$campaignId/sessions/$sessionId/edit';

  static String sessionSummary(String campaignId, String sessionId) =>
      '/campaigns/$campaignId/sessions/$sessionId/summary';

  static String map(String campaignId, String mapId) => '/campaigns/$campaignId/maps/$mapId';

  static String campaignTable(String campaignId) => '/campaigns/$campaignId/table';

  static String campaignDocuments(String campaignId) => '/campaigns/$campaignId/library';

  static String libraryDocument(String docId) => '/library/$docId/view';

  static String character(String id) => '/characters/$id';

  static String characterEdit(String id) => '/characters/$id/edit';
}
