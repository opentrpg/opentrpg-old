import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../activity/activity_scope.dart';
import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/cache/stale_data.dart';
import '../../../core/characters/models.dart';
import '../../../core/network/api_error.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/app_icon.dart';
import '../../../core/theme/components.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/resin.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../core/ui/detail_widgets.dart' show diceDockHeight, docksDiceButton;
import '../../../core/ui/offline_widgets.dart';
import '../../../core/ui/short_screen.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/ui/confirm_dialog.dart';
import '../../campaigns/ui/feedback.dart';
import '../../campaigns/ui/general/campaign_section_page.dart';
import '../../dice/ui/dice_sheet.dart';
import '../data/characters_controller.dart';
import '../data/characters_repository.dart';
import '../data/view_mode_controller.dart';
import '../domain/character_permissions.dart';
import 'change_owner_dialog.dart';
import 'character_avatar.dart';
import 'character_detail_tabs.dart';

/// A character: its name and headline in the app bar over two main tabs,
/// "Combate" (the combat view of its game system, with nothing else above it)
/// and "Detalle" (the header with the status and the actions of the
/// character over [CharacterDetailTabs]: the sub-tabs of the system,
/// Inventario and Notas). The main view and the last sub-tab are remembered
/// per character. A dice button floats over every tab. On a short screen (a
/// phone in landscape, [isShortScreen]) the app bar scrolls away with the
/// content and comes back as soon as the user scrolls up a little.
class CharacterPage extends ConsumerWidget {
  const CharacterPage({super.key, required this.characterId});

  final String characterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(characterControllerProvider(characterId));
    return detail.when(
      skipLoadingOnReload: true,
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Personaje')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (error, _) => Scaffold(
        appBar: AppBar(title: const Text('Personaje')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(describeCharacterError(error), textAlign: TextAlign.center),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(characterControllerProvider(characterId)),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Reintentar'),
                ),
              ],
            ),
          ),
        ),
      ),
      // The rolls of the whole page (the combat tab included, not only the
      // tabs of the detail) reach the DMs as this character's.
      data: (character) => ActivityScope(
        campaignId: character.campaignId,
        characterId: character.id,
        child: _CharacterView(character: character),
      ),
    );
  }
}

/// The main tabs, in the order of [CharacterView].
const _tabs = [
  Tab(key: Key('tab-combat'), text: 'Combate'),
  Tab(key: Key('tab-detail'), text: 'Detalle'),
];

class _CharacterView extends ConsumerStatefulWidget {
  const _CharacterView({required this.character});

  final CharacterDetail character;

  @override
  ConsumerState<_CharacterView> createState() => _CharacterViewState();
}

class _CharacterViewState extends ConsumerState<_CharacterView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  CharacterDetail get character => widget.character;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(characterViewProvider(widget.character.id));
    _tabController = TabController(length: _tabs.length, initialIndex: initial.index, vsync: this)
      ..addListener(_rememberView)
      ..addListener(_onTabChanged);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  /// The header sliver belongs to "Detalle" only: rebuild when the tab moves.
  void _onTabChanged() => setState(() {});

  /// Stores the main view once the change settles (not on every animation tick).
  void _rememberView() {
    if (_tabController.indexIsChanging) return;
    ref
        .read(characterViewProvider(character.id).notifier)
        .select(CharacterView.values[_tabController.index]);
  }

  CharacterController _controller(WidgetRef ref) =>
      ref.read(characterControllerProvider(character.id).notifier);

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmAction(
      context,
      title: 'Eliminar personaje',
      message: '¿Seguro que quieres eliminar a "${character.name}"? No se puede deshacer.',
      confirmLabel: 'Eliminar',
    );
    if (!confirmed || !context.mounted) return;
    final router = GoRouter.of(context);
    final done = await runAction(
      context,
      () => _controller(ref).delete(),
      success: 'Personaje eliminado.',
      describe: describeCharacterError,
    );
    if (!done) return;
    if (router.canPop()) {
      router.pop();
    } else {
      router.go(AppRoutes.campaignSection(character.campaignId, CampaignSection.characters));
    }
  }

  /// DM only: hands the character to a player or turns it into an NPC.
  Future<void> _changeOwner(BuildContext context, WidgetRef ref) async {
    final members =
        ref.read(campaignDetailControllerProvider(character.campaignId)).value?.members ?? const [];
    final picked = await pickCharacterOwner(
      context,
      characterName: character.name,
      members: members,
      currentOwnerUserId: character.ownerUserId,
    );
    if (picked == null || !context.mounted) return;
    final name = members.where((m) => m.userId == picked.userId).firstOrNull?.displayName;
    await runAction(
      context,
      () => _controller(ref).setOwner(picked.userId),
      success: name == null
          ? '${character.name} es ahora un PNJ.'
          : '${character.name} es ahora de $name.',
      describe: describeCharacterError,
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authControllerProvider);
    final myUserId = auth is AuthSignedIn ? auth.user.id : '';
    final campaign = ref.watch(campaignDetailControllerProvider(character.campaignId));
    final permissions = CharacterPermissions(
      character: character,
      myUserId: myUserId,
      myRole: campaign.value?.myRole,
    );
    final system = ref.watch(campaignSystemUiProvider(character.campaignId));
    final onDetail = _tabController.index == CharacterView.detail.index;
    // On a short screen (a phone in landscape) the app bar scrolls away with
    // the content of each main view and comes back as soon as the user
    // scrolls up a little; in portrait it stays over both.
    final short = isShortScreen(context);
    final title = _title(context, system);
    final actions = _actions(context, permissions);
    // In the detail pane of the desktop the two tabs sit at the start
    // instead of each taking half of a wide pane.
    final inDetailPane = ListDetailScope.maybeOf(context) != null;
    final tabBar = TabBar(
      key: const Key('character-tabs'),
      controller: _tabController,
      isScrollable: inDetailPane,
      tabAlignment: inDetailPane ? TabAlignment.start : null,
      tabs: _tabs,
    );
    final detailHeader = SliverToBoxAdapter(
      child: _Header(
        system: system,
        character: character,
        permissions: permissions,
        // In the detail pane of the desktop its header already has the
        // short line (when there is one): not twice.
        showHeadline: !inDetailPane || system.characterHeadline(character, compact: true) == null,
        onSubmit: () => runAction(
          context,
          () async {
            await _controller(ref).submit();
          },
          success: 'Enviado al DM para aprobación',
          describe: describeCharacterError,
        ),
        onActivate: () => runAction(
          context,
          () => _controller(ref).activate(),
          success: 'Personaje activado.',
          describe: describeCharacterError,
        ),
      ),
    );
    final combat = system.combatView(
      context,
      character,
      canEdit: permissions.canEdit,
      isDm: permissions.isDm,
      scrollingHeader: short ? AppBar(title: title, actions: actions, bottom: tabBar) : null,
    );
    final detail = CharacterDetailTabs(character: character, permissions: permissions);

    final Widget body;
    if (short) {
      // Each main view carries the app bar in its own scroll: the combat view
      // floats it with the status of the character; "Detalle" with its header.
      body = SafeArea(
        bottom: false,
        child: TabBarView(
          controller: _tabController,
          children: [
            combat,
            NestedScrollView(
              floatHeaderSlivers: true,
              headerSliverBuilder: (context, _) => [
                SliverAppBar(
                  floating: true,
                  snap: true,
                  title: title,
                  actions: actions,
                  bottom: tabBar,
                ),
                detailHeader,
              ],
              body: detail,
            ),
          ],
        ),
      );
    } else {
      body = NestedScrollView(
        headerSliverBuilder: (context, _) => [if (onDetail) detailHeader],
        body: TabBarView(controller: _tabController, children: [combat, detail]),
      );
    }

    final dice = DiceFab(onPressed: () => showDiceSheet(context));
    // The dice button sits in a dock under the content, so that it never
    // covers a control of the sheet; on a short screen it floats instead.
    final docked = docksDiceButton(context);
    return Scaffold(
      appBar: short ? null : AppBar(title: title, actions: actions, bottom: tabBar),
      floatingActionButton: docked ? null : dice,
      bottomNavigationBar: docked ? DiceDock(child: dice) : null,
      body: OfflineBannerLayout(
        scopes: [staleTree(CharactersRepository.characterPath(character.id))],
        child: body,
      ),
    );
  }

  /// The name and the compact headline of the app bar.
  Widget _title(BuildContext context, GameSystemUi system) {
    final headline = system.characterHeadline(character, compact: true);
    return system.characterAccent(
      character,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            character.name,
            key: const Key('character-title'),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (headline != null)
            DefaultTextStyle.merge(
              key: const Key('character-headline'),
              style: Theme.of(context).textTheme.bodySmall,
              child: headline,
            ),
        ],
      ),
    );
  }

  /// The menu of the app bar: "Cambiar jugador" (DM) and "Eliminar".
  List<Widget> _actions(BuildContext context, CharacterPermissions permissions) => [
    if (permissions.canDelete || permissions.isDm)
      PopupMenuButton<String>(
        key: const Key('character-menu'),
        onSelected: (value) =>
            value == 'owner' ? _changeOwner(context, ref) : _delete(context, ref),
        itemBuilder: (_) => [
          if (permissions.isDm)
            const PopupMenuItem(
              key: Key('character-menu-owner'),
              value: 'owner',
              child: Text('Cambiar jugador'),
            ),
          if (permissions.canDelete) const PopupMenuItem(value: 'delete', child: Text('Eliminar')),
        ],
      ),
  ];
}

class _Header extends StatelessWidget {
  const _Header({
    required this.system,
    required this.character,
    required this.permissions,
    required this.onSubmit,
    required this.onActivate,
    this.showHeadline = true,
  });

  final GameSystemUi system;
  final CharacterDetail character;
  final CharacterPermissions permissions;

  /// Whether the race, the classes and the level go beside the portrait.
  final bool showHeadline;
  final VoidCallback onSubmit;
  final VoidCallback onActivate;

  @override
  Widget build(BuildContext context) {
    final c = character;
    final pending = c.pendingChangeRequests.where((r) => r.isPending).length;

    return system.characterAccent(
      c,
      child: Builder(builder: (context) => _buildHeader(context, pending)),
    );
  }

  Widget _buildHeader(BuildContext context, int pending) {
    final c = character;
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final headline = showHeadline ? system.characterHeadline(c) : null;
    // Who plays it: the name is already in the app bar.
    final owner = c.ownerUserId == null ? 'PNJ' : c.ownerDisplayName ?? 'Jugador';
    final identity = Column(
      key: const Key('character-identity'),
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ?headline,
        const SizedBox(height: 4),
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(
              owner,
              key: const Key('character-owner'),
              style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
            ),
            Chip(
              key: const Key('character-status'),
              label: Text(c.status.label),
              labelStyle: theme.textTheme.labelSmall,
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              padding: EdgeInsets.zero,
            ),
            ...system.characterBadges(c),
            if (pending > 0)
              ActionChip(
                key: const Key('character-pending'),
                avatar: const Icon(Icons.hourglass_top, size: 16),
                label: Text(
                  pending == 1 ? '1 solicitud pendiente' : '$pending solicitudes pendientes',
                ),
                visualDensity: VisualDensity.compact,
                onPressed: () => context.push(AppRoutes.changeRequests(c.campaignId)),
              ),
          ],
        ),
      ],
    );
    final actions = Wrap(
      key: const Key('character-actions'),
      spacing: 8,
      runSpacing: 8,
      children: [
        ...system.characterActions(context, c, isDm: permissions.isDm),
        if (permissions.canEdit)
          OfflineAware(
            builder: (context, canWrite) => FilledButton.tonalIcon(
              key: const Key('character-edit'),
              style: tonalButtonStyle(context),
              onPressed: !canWrite ? null : () => context.push(AppRoutes.characterEdit(c.id)),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar hoja'),
            ),
          ),
        if (permissions.canSubmit)
          FilledButton.icon(
            key: const Key('character-submit'),
            onPressed: onSubmit,
            icon: const Icon(Icons.send_outlined),
            label: const Text('Enviar al DM'),
          ),
        if (permissions.canActivate)
          FilledButton.icon(
            key: const Key('character-activate'),
            onPressed: onActivate,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Activar'),
          ),
      ],
    );
    // One row: the portrait, its identity with the status beside it, and the
    // buttons at the end, centred on the portrait. When they do not fit
    // (a phone, a large text) the buttons go under the identity, at its start.
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        key: const Key('character-header'),
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CharacterAvatar(character: c, canEdit: permissions.canEdit),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 16,
              runSpacing: 8,
              children: [identity, actions],
            ),
          ),
        ],
      ),
    );
  }
}

/// The dock of the dice button under the content of the sheet: a strip of
/// [diceDockHeight] on the page colour, closed above by a 1 px rule in
/// [AppTokens.rune], with the die at its end. Key `dice-dock`.
class DiceDock extends StatelessWidget {
  const DiceDock({super.key = const Key('dice-dock'), required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: tokens.rune.withValues(alpha: 0.8))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: diceDockHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [child]),
          ),
        ),
      ),
    );
  }
}

/// The dice button of the sheet: a resin die ([ResinSurface], rounded 16) with
/// the d20 in [AppTokens.bone]; flat, without the shadow ring of a regular
/// floating button. Key `dice-fab`, tooltip "Dados".
class DiceFab extends StatelessWidget {
  const DiceFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  static const _shape = RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(16)));

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return FloatingActionButton(
      key: const Key('dice-fab'),
      tooltip: 'Dados',
      onPressed: onPressed,
      backgroundColor: tokens.ember,
      foregroundColor: tokens.bone,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      shape: _shape,
      clipBehavior: Clip.antiAlias,
      child: SizedBox.expand(
        child: ResinSurface(
          key: const Key('dice-fab-resin'),
          shape: _shape,
          child: Center(child: AppIcon(AppIcons.d20, size: 30, color: tokens.bone)),
        ),
      ),
    );
  }
}
