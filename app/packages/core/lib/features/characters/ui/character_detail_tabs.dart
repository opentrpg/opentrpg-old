import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../../../l10n/core_l10n.dart';
import '../../activity/activity_scope.dart';
import '../../items/ui/inventory_tab.dart';
import '../data/view_mode_controller.dart';
import '../domain/character_permissions.dart';
import 'notes_tab.dart';
import '../../../core/theme/icon_label.dart';
import '../../../core/theme/icons.dart';

class CharacterDetailTabs extends ConsumerStatefulWidget {
  const CharacterDetailTabs({
    super.key,
    required this.character,
    required this.permissions,
    this.session,
  });

  final CharacterDetail character;
  final CharacterPermissions permissions;

  final Widget? session;

  @override
  ConsumerState<CharacterDetailTabs> createState() => _CharacterDetailTabsState();
}

class _CharacterDetailTabsState extends ConsumerState<CharacterDetailTabs>
    with TickerProviderStateMixin {
  TabController? _controller;

  List<String> _tabIds = const [];

  bool get _hasSession => widget.session != null;

  int get _offset => _hasSession ? 1 : 0;

  String get _id => widget.character.id;

  List<SheetTab> _sheetTabs() {
    final character = widget.character;
    final system = ref.watch(campaignSystemUiProvider(character.campaignId));
    final l10n = context.l10n;
    return [
      ...system.detailTabs(
        character,
        canEdit: widget.permissions.canEdit,
        isDm: widget.permissions.isDm,
      ),
      SheetTab(
        id: 'inventory',
        icon: AppIcons.backpack,
        label: l10n.characterDetailInventory,
        builder: (_) => InventoryTab(character: character),
      ),
      SheetTab(
        id: 'notes',
        icon: AppIcons.quill,
        label: l10n.characterDetailNotes,
        builder: (_) => NotesTab(character: character),
      ),
    ];
  }

  TabController _controllerFor(List<SheetTab> tabs) {
    final onSession = _hasSession && ref.read(playerSessionTabProvider(_id));
    final stored = ref.read(characterTabProvider(_id));
    final tab = tabs.indexWhere((t) => t.id == stored);
    return TabController(
      length: tabs.length + _offset,
      initialIndex: onSession ? 0 : _offset + (tab < 0 ? 0 : tab),
      vsync: this,
    )..addListener(_remember);
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _remember() {
    final controller = _controller;
    if (controller == null || controller.indexIsChanging) return;
    final index = controller.index;
    if (_hasSession) ref.read(playerSessionTabProvider(_id).notifier).select(index == 0);
    if (index < _offset) return;
    ref.read(characterTabProvider(_id).notifier).select(_tabIds[index - _offset]);
  }

  @override
  Widget build(BuildContext context) {
    final tabs = _sheetTabs();
    final ids = [for (final tab in tabs) tab.id];
    if (_controller == null || !_sameIds(ids, _tabIds)) {
      final old = _controller?..removeListener(_remember);
      if (old != null) WidgetsBinding.instance.addPostFrameCallback((_) => old.dispose());
      _tabIds = ids;
      _controller = _controllerFor(tabs);
    }
    final controller = _controller!;
    final session = widget.session;
    return ActivityScope(
      campaignId: widget.character.campaignId,
      characterId: widget.character.id,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          children: [
            TabBar.secondary(
              key: const Key('character-detail-tabs'),
              controller: controller,
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              tabs: [
                if (session != null)
                  IconTab(
                    key: const Key('tab-session'),
                    icon: AppIcons.campfire,
                    text: context.l10n.characterDetailSession,
                  ),
                for (final tab in tabs) IconTab(key: tab.tabKey, icon: tab.icon, text: tab.label),
              ],
            ),
            Expanded(
              child: TabBarView(
                controller: controller,
                children: [
                  ?session,
                  for (final tab in tabs) Builder(builder: tab.builder),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

bool _sameIds(List<String> a, List<String> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}
