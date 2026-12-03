import 'package:go_router/go_router.dart';

import '../../features/campaigns/ui/assign_characters_page.dart';
import '../../features/change_requests/ui/change_requests_page.dart';
import '../../features/characters/ui/character_page.dart';
import '../../features/characters/ui/sheet_editor_page.dart';
import '../../features/compendium/ui/compendium_page.dart';
import '../../features/content_packs/ui/campaign_content_setup_page.dart';
import '../../features/library/ui/library_page.dart';
import '../../features/library/ui/pdf_viewer_page.dart';
import '../../features/lore/ui/lore_editor_page.dart';
import '../../features/lore/ui/lore_entry_page.dart';
import '../../features/maps/ui/campaign_table_page.dart';
import '../../features/maps/ui/map_viewer_page.dart';
import '../../features/sessions/ui/session_form_page.dart';
import '../../features/sessions/ui/session_page.dart';
import '../../features/sessions/ui/summary_editor_page.dart';
import '../../features/items/ui/shop_page.dart';
import '../../features/items/ui/transactions_page.dart';
import 'app_routes.dart';

final List<RouteBase> campaignPageRoutes = [
  GoRoute(
    path: AppRoutes.campaignChangeRequests,
    builder: (context, state) => ChangeRequestsPage(campaignId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.campaignShop,
    builder: (context, state) => ShopPage(
      campaignId: state.pathParameters['id']!,
      shopId: state.pathParameters['shopId']!,
      characterId: state.uri.queryParameters['character'],
    ),
  ),
  GoRoute(
    path: AppRoutes.campaignTransactions,
    builder: (context, state) => TransactionsPage(campaignId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.campaignLoreNew,
    builder: (context, state) => LoreEditorPage(
      campaignId: state.pathParameters['id']!,
      initialParentId: state.uri.queryParameters['parentId'],
    ),
  ),
  GoRoute(
    path: AppRoutes.campaignLoreEntry,
    builder: (context, state) => LoreEntryPage(
      campaignId: state.pathParameters['id']!,
      entryId: state.pathParameters['entryId']!,
    ),
  ),
  GoRoute(
    path: AppRoutes.campaignLoreEdit,
    builder: (context, state) => LoreEditorPage(
      campaignId: state.pathParameters['id']!,
      entryId: state.pathParameters['entryId'],
    ),
  ),
  GoRoute(
    path: AppRoutes.campaignMap,
    builder: (context, state) => MapViewerPage(
      campaignId: state.pathParameters['id']!,
      mapId: state.pathParameters['mapId']!,
    ),
  ),
  GoRoute(
    path: AppRoutes.campaignTablePath,
    builder: (context, state) => CampaignTablePage(campaignId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.campaignSessionNew,
    builder: (context, state) => SessionFormPage(campaignId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.campaignSession,
    builder: (context, state) => SessionPage(
      campaignId: state.pathParameters['id']!,
      sessionId: state.pathParameters['sessionId']!,
    ),
  ),
  GoRoute(
    path: AppRoutes.campaignSessionEdit,
    builder: (context, state) => SessionFormPage(
      campaignId: state.pathParameters['id']!,
      sessionId: state.pathParameters['sessionId'],
    ),
  ),
  GoRoute(
    path: AppRoutes.campaignSessionSummary,
    builder: (context, state) => SummaryEditorPage(
      campaignId: state.pathParameters['id']!,
      sessionId: state.pathParameters['sessionId']!,
    ),
  ),
  GoRoute(
    path: AppRoutes.campaignLibrary,
    builder: (context, state) => LibraryPage(campaignId: state.pathParameters['id']),
  ),
  GoRoute(
    path: AppRoutes.campaignCompendiumPath,
    builder: (context, state) => CompendiumPage(campaignId: state.pathParameters['id']),
  ),
  GoRoute(
    path: AppRoutes.campaignContentSetupPath,
    builder: (context, state) => CampaignContentSetupPage(campaignId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.assignCharactersPath,
    builder: (context, state) => AssignCharactersPage(campaignId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.libraryViewer,
    builder: (context, state) => PdfViewerPage(documentId: state.pathParameters['docId']!),
  ),
  GoRoute(
    path: AppRoutes.characterDetail,
    builder: (context, state) => CharacterPage(characterId: state.pathParameters['id']!),
  ),
  GoRoute(
    path: AppRoutes.characterEditor,
    builder: (context, state) => SheetEditorPage(characterId: state.pathParameters['id']!),
  ),
];
