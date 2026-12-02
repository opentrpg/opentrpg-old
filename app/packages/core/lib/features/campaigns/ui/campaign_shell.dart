import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/cache/stale_data.dart';
import '../../../core/characters/models.dart';
import '../../../core/network/api_error.dart';
import '../../../core/realtime/connection_banner.dart';
import '../../../core/realtime/realtime_events.dart';
import '../../../core/realtime/realtime_provider.dart';
import '../../../core/realtime/realtime_status_icon.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/reserved_gold.dart';
import '../../../core/theme/textures.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../core/ui/app_message.dart';
import '../../../core/ui/offline_widgets.dart';
import '../../characters/data/characters_controller.dart';
import '../../characters/data/characters_repository.dart';
import '../../session/data/session_controllers.dart';
import '../../session/ui/player/messages_inbox.dart';
import '../data/campaigns_controller.dart';
import '../data/campaigns_repository.dart';
import '../domain/campaign_models.dart';
import 'assign_characters_page.dart';
import 'general/campaign_section_page.dart';
import '../../desktop/data/desktop_workspace.dart';

/// Index of each branch of the campaign shell (see `campaignShellRoutes`).
abstract final class CampaignBranches {
  static const general = 0;
  static const dm = 1;
  static const player = 2;
  static const characters = 3;
}

enum _MenuAction { changeRequests, transactions, settings, documents }

/// Frame of a campaign: app bar (back arrow to Campañas, the campaign name with
/// the role under it, the real-time status, one action with an icon and the
/// overflow menu) and a navigation bar (a rail from 840 dp) with "Mesa del DM"
/// (DM and Owner) or "Mi sesión" (Player), "Personajes" and "Campaña".
///
/// The only visible action is the one the role uses most: "Por aprobar" for
/// DMs (with the count of pending requests and rests) and "Mensajes" for
/// players (with the unread ones). The rest live in the overflow menu, each
/// with its icon and label.
///
/// The app bar always offers the way back to Campañas, whatever the tab and
/// however the campaign was opened. The system back button first returns to
/// the tab of the role, then leaves the campaign (to the screen that opened it,
/// or to Campañas when the campaign was the first screen), never closing the
/// app.
///
/// While mounted it keeps the realtime connection of the campaign open
/// ([campaignRealtimeProvider]) and tells players when the DM forces a rest or
/// sends them a secret message.
class CampaignShell extends ConsumerStatefulWidget {
  const CampaignShell({super.key, required this.campaignId, required this.navigationShell});

  final String campaignId;
  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<CampaignShell> createState() => _CampaignShellState();
}

class _CampaignShellState extends ConsumerState<CampaignShell> {
  ProviderSubscription<Object?>? _realtime;
  StreamSubscription<CampaignEvent>? _notices;

  String get campaignId => widget.campaignId;
  StatefulNavigationShell get navigationShell => widget.navigationShell;

  @override
  void initState() {
    super.initState();
    _listenRealtime();
  }

  @override
  void didUpdateWidget(CampaignShell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.campaignId != widget.campaignId) {
      _stopRealtime();
      _listenRealtime();
    }
  }

  @override
  void dispose() {
    _stopRealtime();
    super.dispose();
  }

  void _listenRealtime() {
    _realtime = ref.listenManual(campaignRealtimeProvider(campaignId), (_, _) {});
    _notices = ref.read(realtimeHubProvider).events.listen(_onRealtimeEvent);
  }

  void _stopRealtime() {
    _realtime?.close();
    _realtime = null;
    unawaited(_notices?.cancel());
    _notices = null;
  }

  /// The user is no longer a member: back to the campaign list with a notice.
  void _onMembershipRemoved() {
    ref.invalidate(campaignsControllerProvider);
    final messenger = ScaffoldMessenger.maybeOf(context);
    final router = GoRouter.of(context);
    router.go(AppRoutes.home);
    if (messenger != null) {
      showAppMessageWith(
        messenger,
        'Ya no formas parte de esta campaña',
        key: const Key('realtime-notice-removed'),
      );
    }
  }

  /// The character [characterId] when it belongs to the user (the game system
  /// tells its own notices about it), or null: someone else's, or offline.
  Future<CharacterDetail?> _ownCharacter(String characterId) async {
    final auth = ref.read(authControllerProvider);
    final myUserId = auth is AuthSignedIn ? auth.user.id : null;
    if (myUserId == null) return null;
    final known = ref.read(campaignCharactersControllerProvider(campaignId)).value;
    if (known != null &&
        !known.any(
          (c) => c.id.toLowerCase() == characterId.toLowerCase() && c.ownerUserId == myUserId,
        )) {
      return null;
    }
    try {
      final character = await ref.read(characterControllerProvider(characterId).future);
      return character.ownerUserId == myUserId ? character : null;
    } catch (_) {
      // Not the owner (no access to the sheet) or offline: the sheet shows
      // what changed when it loads.
      return null;
    }
  }

  /// The notice of an event of the game system (D&D 5e: "¡Puedes subir a
  /// nivel N!", "El DM ha declarado un descanso").
  Future<void> _announceSystemEvent(UnknownCampaignEvent event) async {
    final notice = await ref
        .read(campaignSystemUiProvider(campaignId))
        .playerNotice(event, ownCharacter: _ownCharacter);
    if (notice == null || !mounted) return;
    final key = 'realtime-notice-${notice.id}';
    final icon = notice.icon;
    final tokens = context.tokens;
    showAppMessage(
      context,
      notice.text,
      key: Key(key),
      icon: icon == null
          ? null
          : AppIcon(icon, key: Key('$key-icon'), size: 20, color: tokens.ember),
      action: notice.openSession
          ? SnackBarAction(
              label: 'Ver',
              onPressed: () => navigationShell.goBranch(CampaignBranches.player),
            )
          : null,
    );
  }

  /// "El DM aceptó/rechazó …" for the requester, with a shortcut to the sheet.
  Future<void> _announceResolvedRequest(String? requestId) async {
    if (requestId == null) return;
    try {
      final request = await ref.read(charactersRepositoryProvider).changeRequest(requestId);
      if (!mounted) return;
      final verb = switch (request.status) {
        ChangeRequestStatus.approved => 'aceptó',
        ChangeRequestStatus.rejected => 'rechazó',
        _ => null,
      };
      if (verb == null) return;
      final what = request.type == ChangeRequestType.activate
          ? 'tu personaje ${request.characterName}'
          : 'tu solicitud (${request.type.label.toLowerCase()}) de ${request.characterName}';
      final comment = request.comment == null ? '' : ': ${request.comment}';
      showAppMessage(
        context,
        'El DM $verb $what$comment',
        action: SnackBarAction(
          label: 'Ver',
          onPressed: () => context.push(AppRoutes.character(request.characterId)),
        ),
        key: const Key('realtime-notice-request-resolved'),
      );
    } catch (_) {
      // Offline or no longer visible: the sheet shows the outcome when it loads.
    }
  }

  /// Banner for players (the DM is the one who caused these events).
  void _onRealtimeEvent(CampaignEvent received) {
    if (!mounted || !received.isFor(campaignId)) return;
    final event = received;
    if (event is MembershipRemoved) {
      _onMembershipRemoved();
      return;
    }
    if (event is ChangeRequestResolved) {
      unawaited(_announceResolvedRequest(event.entityId));
      return;
    }
    final role = ref.read(campaignDetailControllerProvider(campaignId)).value?.myRole;
    if (role == null || role.isAtLeastDm) return;
    if (event is UnknownCampaignEvent) {
      unawaited(_announceSystemEvent(event));
      return;
    }
    if (event is! MessageReceived) return;
    const key = 'realtime-notice-message';
    final tokens = context.tokens;
    showAppMessage(
      context,
      'Mensaje del DM',
      key: const Key(key),
      icon: AppIcon(AppIcons.seal, key: const Key('$key-icon'), size: 20, color: tokens.blood),
      action: SnackBarAction(
        label: 'Ver',
        onPressed: () => navigationShell.goBranch(CampaignBranches.player),
      ),
    );
  }

  /// Branch of the role: "Mesa del DM", "Mi sesión" or "Campaña" while unknown.
  int _roleBranch(CampaignRole? role) => switch (role) {
    null => CampaignBranches.general,
    CampaignRole.player => CampaignBranches.player,
    _ => CampaignBranches.dm,
  };

  /// Leaves the campaign for the Campañas tab.
  void _goHome() => GoRouter.of(context).go(AppRoutes.home);

  /// System back: the tab of the role first, then out of the campaign.
  void _onBack(CampaignRole? role) {
    final roleBranch = _roleBranch(role);
    if (navigationShell.currentIndex != roleBranch) {
      navigationShell.goBranch(roleBranch);
      return;
    }
    final navigator = Navigator.of(context, rootNavigator: true);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      _goHome();
    }
  }

  /// Space between the title and the buttons, narrower than the standard 16
  /// so a campaign name keeps one more word per line.
  static const _titleSpacing = 4.0;

  void _onMenu(BuildContext context, _MenuAction action) => switch (action) {
    _MenuAction.changeRequests => context.push(AppRoutes.changeRequests(campaignId)),
    _MenuAction.transactions => context.push(AppRoutes.transactions(campaignId)),
    _MenuAction.settings => context.push(
      AppRoutes.campaignSection(campaignId, CampaignSection.settings),
    ),
    _MenuAction.documents => context.push(AppRoutes.campaignDocuments(campaignId)),
  };

  /// Entries of the overflow menu: everything but the role's visible action.
  List<PopupMenuEntry<_MenuAction>> _menuItems(CampaignRole? role) => [
    if (role != null && !role.isAtLeastDm)
      const _MenuItem(
        key: Key('campaign-menu-change-requests'),
        value: _MenuAction.changeRequests,
        icon: AppIcons.quill,
        label: 'Solicitudes de cambio',
      ),
    if (role != null)
      const _MenuItem(
        key: Key('campaign-menu-transactions'),
        value: _MenuAction.transactions,
        icon: AppIcons.coins,
        label: 'Transacciones',
      ),
    const _MenuItem(
      key: Key('campaign-menu-settings'),
      value: _MenuAction.settings,
      icon: AppIcons.gear,
      label: 'Ajustes de la campaña',
    ),
    const _MenuItem(
      key: Key('campaign-menu-documents'),
      value: _MenuAction.documents,
      icon: AppIcons.book,
      label: 'Documentos recomendados',
    ),
  ];

  /// The app bar: its height grows when the campaign name needs two lines.
  /// The name goes in `titleMedium` (Cinzel 16) and the "En vivo" seal beside
  /// the role, so a name of about 35 characters fits in two lines at 400 dp,
  /// also at 1.3x.
  PreferredSizeWidget _appBar(BuildContext context, CampaignDetail? campaign, CampaignRole? role) {
    final name = campaign?.name ?? 'Campaña';
    final subtitle = role == null ? null : campaignRoleTitle(role);
    final theme = Theme.of(context);
    final tokens = context.tokens;
    // Tighter leading than the 1.5 of titleMedium: capitals on two lines.
    final nameStyle = theme.textTheme.titleMedium!.copyWith(color: tokens.bone, height: 1.2);
    final subtitleStyle = theme.textTheme.labelMedium!.copyWith(color: tokens.boneMuted);
    final height = CampaignTitle.heightFor(
      context,
      name: name,
      subtitle: subtitle,
      nameStyle: nameStyle,
      subtitleStyle: subtitleStyle,
      // The width the toolbar leaves to a centred title: the back arrow, one
      // action and the menu, and the spacing around the title.
      maxWidth:
          MediaQuery.sizeOf(context).width -
          kToolbarHeight -
          2 * kMinInteractiveDimension -
          2 * _titleSpacing,
    );
    return AppBar(
      automaticallyImplyLeading: false,
      toolbarHeight: height,
      titleSpacing: _titleSpacing,
      // On a computer, Campañas is in the sidebar.
      leading: ref.watch(desktopUiProvider)
          ? null
          : IconButton(
              key: const Key('campaign-home'),
              tooltip: 'Campañas',
              onPressed: _goHome,
              icon: const BackButtonIcon(),
            ),
      title: CampaignTitle(
        name: name,
        subtitle: subtitle,
        nameStyle: nameStyle,
        subtitleStyle: subtitleStyle,
        status: RealtimeStatusIcon.inline(campaignId: campaignId),
      ),
      actions: [
        if (campaign == null)
          const SizedBox(width: kMinInteractiveDimension)
        else if (campaign.myRole.isAtLeastDm)
          ChangeRequestsButton(
            campaign: campaign,
            onPressed: () => navigationShell.goBranch(CampaignBranches.dm),
          )
        else
          _MessagesButton(campaignId: campaignId),
        PopupMenuButton<_MenuAction>(
          key: const Key('campaign-menu'),
          tooltip: 'Más opciones',
          onSelected: (action) => _onMenu(context, action),
          itemBuilder: (_) => _menuItems(role),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final detail = ref.watch(campaignDetailControllerProvider(campaignId));
    final campaign = detail.value;
    final role = campaign?.myRole;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _onBack(role);
      },
      child: _ModeScaffold(
        campaignId: campaignId,
        role: role,
        navigationShell: navigationShell,
        appBar: _appBar(context, campaign, role),
        body: GrainBackground(
          child: Column(
            children: [
              ConnectionBanner(campaignId: campaignId),
              UnassignedCharactersBanner(campaignId: campaignId),
              Expanded(
                child: OfflineBannerLayout(
                  scopes: [
                    staleTree(CampaignsRepository.campaignPath(campaignId)),
                    if (ref.watch(campaignSystemUiProvider(campaignId)).staleScope(campaignId)
                        case final scope?)
                      staleTree(scope),
                  ],
                  child: detail.when(
                    skipLoadingOnReload: true,
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (error, _) => Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(describeCampaignError(error), textAlign: TextAlign.center),
                            const SizedBox(height: 12),
                            FilledButton.icon(
                              onPressed: () =>
                                  ref.invalidate(campaignDetailControllerProvider(campaignId)),
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reintentar'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    data: (_) => navigationShell,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// What the role means at this table, under the campaign name.
String campaignRoleTitle(CampaignRole role) => role.isAtLeastDm ? 'Mesa del DM' : 'Jugador';

/// The campaign name over its role ("Mesa del DM", "Jugador") and the
/// realtime [status] seal. The name takes a second line before it is cut;
/// [heightFor] is the toolbar height it needs.
class CampaignTitle extends StatelessWidget {
  const CampaignTitle({
    super.key,
    required this.name,
    required this.subtitle,
    required this.nameStyle,
    required this.subtitleStyle,
    this.status,
  });

  final String name;
  final String? subtitle;
  final TextStyle nameStyle;
  final TextStyle subtitleStyle;

  /// The realtime seal ([RealtimeStatusIcon.inline]) after the role.
  final Widget? status;

  static const _padding = 2.0;
  static const _statusGap = 6.0;

  /// Toolbar height for [name] (up to two lines) and the line of [subtitle]
  /// and the seal in [maxWidth], never under the standard one.
  static double heightFor(
    BuildContext context, {
    required String name,
    required String? subtitle,
    required TextStyle nameStyle,
    required TextStyle subtitleStyle,
    required double maxWidth,
  }) {
    final scaler = MediaQuery.textScalerOf(context);
    final direction = Directionality.of(context);
    double measure(String text, TextStyle style, int lines, double width) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: direction,
        textScaler: scaler,
        maxLines: lines,
      )..layout(maxWidth: width < 1 ? 1 : width);
      final height = painter.height;
      painter.dispose();
      return height;
    }

    const seal = RealtimeStatusIcon.inlineSize;
    final roleLine = subtitle == null
        ? seal
        : math.max(seal, measure(subtitle, subtitleStyle, 1, maxWidth - seal - _statusGap));
    final total = measure(name, nameStyle, 2, maxWidth) + roleLine + 2 * _padding;
    return total < kToolbarHeight ? kToolbarHeight : total.ceilToDouble();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          name,
          key: const Key('campaign-title'),
          style: nameStyle,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.center,
        ),
        if (subtitle != null || status != null)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (subtitle != null)
                Flexible(
                  child: Text(
                    subtitle!,
                    key: const Key('campaign-role'),
                    style: subtitleStyle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (subtitle != null && status != null) const SizedBox(width: _statusGap),
              ?status,
            ],
          ),
      ],
    );
  }
}

/// An entry of the overflow menu: its icon and its label.
class _MenuItem extends PopupMenuItem<_MenuAction> {
  const _MenuItem({
    super.key,
    required _MenuAction super.value,
    required this.icon,
    required this.label,
  }) : super(child: null);

  final AppIcons icon;
  final String label;

  @override
  PopupMenuItemState<_MenuAction, _MenuItem> createState() => _MenuItemState();
}

class _MenuItemState extends PopupMenuItemState<_MenuAction, _MenuItem> {
  @override
  Widget? buildChild() => Row(
    children: [
      AppIcon(widget.icon, size: 22),
      const SizedBox(width: 12),
      Flexible(child: Text(widget.label)),
    ],
  );
}

/// "Mensajes" for players: the secret messages of the DM, with the unread
/// count as a badge. A tap opens them at once, over whatever is on screen.
class _MessagesButton extends ConsumerWidget {
  const _MessagesButton({required this.campaignId});

  final String campaignId;

  void _open(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (context) => FractionallySizedBox(
      key: const Key('campaign-messages-sheet'),
      heightFactor: 0.85,
      child: ListView(
        padding: EdgeInsets.fromLTRB(12, 0, 12, 16 + MediaQuery.paddingOf(context).bottom),
        children: [MessagesInbox(campaignId: campaignId)],
      ),
    ),
  );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unread = ref.watch(unreadMessagesCountProvider(campaignId)).value ?? 0;
    return IconButton(
      key: const Key('campaign-messages-button'),
      tooltip: 'Mensajes',
      onPressed: () => _open(context),
      // A count waits for your decision: the gold of the badge theme.
      icon: ReservedGold(
        reason: GoldReason.pending,
        child: Badge(
          key: const Key('campaign-messages-badge'),
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          child: const AppIcon(AppIcons.envelope),
        ),
      ),
    );
  }
}

/// The frame of the campaign views: the app bar over the body and the bar of
/// the role ("Mesa del DM" or "Mi sesión", "Personajes", "Campaña"), a rail
/// from 840 dp ([AdaptiveScaffold]). No bar while the role is unknown.
class _ModeScaffold extends ConsumerWidget {
  const _ModeScaffold({
    required this.campaignId,
    required this.role,
    required this.navigationShell,
    required this.appBar,
    required this.body,
  });

  final String campaignId;
  final CampaignRole? role;
  final StatefulNavigationShell navigationShell;
  final PreferredSizeWidget appBar;
  final Widget body;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = this.role;
    // On a computer the sidebar of the desktop has these places.
    if (role == null || ref.watch(desktopUiProvider)) {
      return AdaptiveScaffold(appBar: appBar, body: body);
    }
    final isDm = role.isAtLeastDm;
    final modeBranch = isDm ? CampaignBranches.dm : CampaignBranches.player;
    final unread = isDm ? 0 : (ref.watch(unreadMessagesCountProvider(campaignId)).value ?? 0);
    final current = navigationShell.currentIndex;
    // Destinations in bar order; the role view comes first.
    final branches = [modeBranch, CampaignBranches.characters, CampaignBranches.general];
    final selected = branches.indexOf(current);

    return AdaptiveScaffold(
      appBar: appBar,
      body: body,
      barKey: const Key('campaign-mode-bar'),
      railKey: const Key('campaign-mode-rail'),
      selectedIndex: selected < 0 ? 0 : selected,
      onDestinationSelected: (index) {
        final branch = branches[index];
        navigationShell.goBranch(branch, initialLocation: branch == current);
      },
      destinations: [
        if (isDm)
          const AdaptiveDestination(
            key: Key('nav-dm'),
            icon: AppIcon(AppIcons.crown),
            label: 'Mesa del DM',
          )
        else
          AdaptiveDestination(
            key: const Key('nav-player'),
            // A count waits for your decision: the gold of the badge theme.
            icon: ReservedGold(
              reason: GoldReason.pending,
              child: Badge(
                key: const Key('nav-player-badge'),
                isLabelVisible: unread > 0,
                label: Text('$unread'),
                child: const AppIcon(AppIcons.hood),
              ),
            ),
            label: 'Mi sesión',
          ),
        const AdaptiveDestination(
          key: Key('nav-characters'),
          icon: AppIcon(AppIcons.users),
          label: 'Personajes',
        ),
        const AdaptiveDestination(
          key: Key('nav-general'),
          icon: AppIcon(AppIcons.compass),
          label: 'Campaña',
        ),
      ],
    );
  }
}

/// "Por aprobar" for DMs, with the count of pending change requests and rest
/// requests as a badge. [onPressed] defaults to the list of change requests.
class ChangeRequestsButton extends ConsumerWidget {
  const ChangeRequestsButton({super.key, required this.campaign, this.onPressed});

  final CampaignDetail campaign;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDm = campaign.myRole.isAtLeastDm;
    final pending = isDm ? ref.watch(pendingApprovalsCountProvider(campaign.id)) : 0;
    return IconButton(
      key: const Key('change-requests-button'),
      tooltip: isDm ? 'Por aprobar' : 'Solicitudes de cambio',
      onPressed: onPressed ?? () => context.push(AppRoutes.changeRequests(campaign.id)),
      // A count waits for your decision: the gold of the badge theme.
      icon: ReservedGold(
        reason: GoldReason.pending,
        child: Badge(
          key: const Key('change-requests-badge'),
          isLabelVisible: pending > 0,
          label: Text('$pending'),
          child: const AppIcon(AppIcons.quill),
        ),
      ),
    );
  }
}
