import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

import '../../features/campaigns/ui/campaign_shell.dart';
import '../../features/campaigns/ui/campaign_characters_page.dart';
import '../../features/campaigns/ui/general/campaign_general_page.dart';
import '../../features/campaigns/ui/general/campaign_section_page.dart';
import '../../features/session/ui/dm/dm_session_page.dart';
import '../../features/session/ui/player/player_session_page.dart';
import 'app_routes.dart';
import 'route_redirects.dart';

List<RouteBase> campaignShellRoutes(GlobalKey<NavigatorState> rootNavigatorKey) => [
  GoRoute(
    path: AppRoutes.campaignDetail,
    redirect: (context, state) => campaignModeRedirect(null, state.uri.path),
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) => CampaignShell(
          campaignId: state.pathParameters['id']!,
          navigationShell: navigationShell,
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: 'general',
                builder: (context, state) =>
                    CampaignGeneralPage(campaignId: state.pathParameters['id']!),
                routes: [
                  for (final section in CampaignSection.values)
                    if (section != CampaignSection.characters)
                      GoRoute(
                        path: section.path,
                        parentNavigatorKey: rootNavigatorKey,
                        builder: (context, state) => CampaignSectionPage(
                          campaignId: state.pathParameters['id']!,
                          section: section,
                        ),
                      ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: 'dm',
                builder: (context, state) => DmSessionPage(campaignId: state.pathParameters['id']!),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: 'player',
                builder: (context, state) =>
                    PlayerSessionPage(campaignId: state.pathParameters['id']!),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: 'characters',
                builder: (context, state) =>
                    CampaignCharactersPage(campaignId: state.pathParameters['id']!),
              ),
            ],
          ),
        ],
      ),
    ],
  ),
];
