import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/auth/auth_controller.dart';
import '../../../core/auth/auth_state.dart';
import '../../../core/cache/stale_data.dart';
import '../../../core/characters/models.dart';
import '../../../core/network/api_error.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/style_background.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../core/ui/detail_widgets.dart' show docksDiceButton;
import '../../../core/ui/offline_widgets.dart';
import '../../../core/ui/short_screen.dart';
import '../../../l10n/core_l10n.dart';
import '../../campaigns/data/campaigns_controller.dart';
import '../../campaigns/ui/feedback.dart';
import '../../dice/ui/dice_sheet.dart';
import '../data/characters_controller.dart';
import '../data/characters_repository.dart';
import '../data/last_character_controller.dart';
import '../data/view_mode_controller.dart';
import '../domain/character_permissions.dart';
import 'character_detail_tabs.dart';
import 'character_header.dart';
import 'character_page_actions.dart';
import 'dice_widgets.dart';
import '../../../core/theme/icon_label.dart';
import '../../../core/theme/icons.dart';

class CharacterPageBody extends ConsumerStatefulWidget {
  const CharacterPageBody({super.key, required this.character});

  final CharacterDetail character;

  @override
  ConsumerState<CharacterPageBody> createState() => CharacterPageBodyState();
}

class CharacterPageBodyState extends ConsumerState<CharacterPageBody>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;

  CharacterDetail get character => widget.character;

  @override
  void initState() {
    super.initState();
    final initial = ref.read(characterViewProvider(widget.character.id));
    _tabController =
        TabController(length: CharacterView.values.length, initialIndex: initial.index, vsync: this)
          ..addListener(_rememberView)
          ..addListener(_onTabChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _rememberCharacter());
  }

  void _rememberCharacter() {
    if (!mounted) return;
    final auth = ref.read(authControllerProvider);
    if (auth is! AuthSignedIn || character.ownerUserId != auth.user.id) return;
    ref.read(lastCharacterProvider(character.campaignId).notifier).select(character.id);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _onTabChanged() => setState(() {});

  void _rememberView() {
    if (_tabController.indexIsChanging) return;
    ref
        .read(characterViewProvider(character.id).notifier)
        .select(CharacterView.values[_tabController.index]);
  }

  CharacterController _controller(WidgetRef ref) =>
      ref.read(characterControllerProvider(character.id).notifier);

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
    final short = isShortScreen(context);
    final l10n = context.l10n;
    final title = buildCharacterTitle(context, system, character);
    final actions = buildCharacterMenu(context, ref, character, permissions);
    final inDetailPane = ListDetailScope.maybeOf(context) != null;
    final tabBar = TabBar(
      key: const Key('character-tabs'),
      controller: _tabController,
      isScrollable: inDetailPane,
      tabAlignment: inDetailPane ? TabAlignment.start : null,
      tabs: [
        IconTab(
          key: const Key('tab-combat'),
          icon: AppIcons.sword,
          text: l10n.characterPageTabCombat,
        ),
        IconTab(
          key: const Key('tab-detail'),
          icon: AppIcons.scroll,
          text: l10n.characterPageTabDetail,
        ),
      ],
    );
    final detailHeader = SliverToBoxAdapter(
      child: CharacterHeader(
        system: system,
        character: character,
        permissions: permissions,
        showHeadline: !inDetailPane || system.characterHeadline(character, compact: true) == null,
        onSubmit: () => runAction(
          context,
          () async {
            await _controller(ref).submit();
          },
          success: l10n.characterPageSubmitted(system.gameMasterTerm(context).short),
          describe: describeCharacterError,
        ),
        onActivate: () => runAction(
          context,
          () => _controller(ref).activate(),
          success: l10n.characterPageActivated,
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
    final docked = docksDiceButton(context);
    return Scaffold(
      appBar: short ? null : AppBar(title: title, actions: actions, bottom: tabBar),
      floatingActionButton: docked ? null : dice,
      bottomNavigationBar: docked ? DiceDock(child: dice) : null,
      body: StyleBackground(
        child: OfflineBannerLayout(
          scopes: [staleTree(CharactersRepository.characterPath(character.id))],
          child: body,
        ),
      ),
    );
  }
}
