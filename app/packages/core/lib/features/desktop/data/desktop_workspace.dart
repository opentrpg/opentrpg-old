import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/router/app_router.dart';
import '../../../core/storage/local_preferences.dart';
import 'desktop_workspace_state.dart';

export 'desktop_tabs_host.dart';
export 'desktop_workspace_state.dart';

final desktopUiProvider = Provider<bool>((ref) => false);

String desktopWorkspaceKey(String userId) => 'desktop.$userId.workspace';

class DesktopWorkspace extends Notifier<DesktopWorkspaceState> {
  DesktopWorkspace(this.userId);

  final String userId;
  var _ids = 0;

  String _newId() => 'tab-${_ids++}';

  @override
  DesktopWorkspaceState build() => _load() ?? _fresh(ref.read(routerInitialLocationProvider));

  DesktopWorkspaceState _fresh(String location) => DesktopWorkspaceState(
    tabs: [DesktopTab(id: _newId(), location: location)],
    active: 0,
    campaignId: campaignIdOf(location),
  );

  DesktopWorkspaceState? _load() {
    final raw = ref.read(localPreferencesProvider)?.getString(desktopWorkspaceKey(userId));
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, Object?>;
      final locations = (json['tabs']! as List).cast<String>();
      if (locations.isEmpty) return null;
      return DesktopWorkspaceState(
        tabs: [for (final location in locations) DesktopTab(id: _newId(), location: location)],
        active: ((json['active'] as num?)?.toInt() ?? 0).clamp(0, locations.length - 1),
        campaignId: json['campaign'] as String?,
        collapsed: json['collapsed'] == true,
      );
    } on Object {
      return null;
    }
  }

  void _set(DesktopWorkspaceState next) {
    state = next;
    ref
        .read(localPreferencesProvider)
        ?.setString(
          desktopWorkspaceKey(userId),
          jsonEncode({
            'tabs': [for (final tab in next.tabs) tab.location],
            'active': next.active,
            'campaign': next.campaignId,
            'collapsed': next.collapsed,
          }),
        )
        .ignore();
  }

  void activate(int index) {
    if (index < 0 || index >= state.tabs.length || index == state.active) return;
    _set(
      state.copyWith(
        active: index,
        campaignId: campaignIdOf(state.tabs[index].location) ?? state.campaignId,
      ),
    );
  }

  String open(String location, {bool activate = true}) {
    final tab = DesktopTab(id: _newId(), location: location);
    final at = state.active + 1;
    _set(
      state.copyWith(
        tabs: [...state.tabs]..insert(at, tab),
        active: activate ? at : state.active,
        campaignId: activate ? campaignIdOf(location) ?? state.campaignId : null,
      ),
    );
    return tab.id;
  }

  void duplicate(String id) {
    final index = state.tabs.indexWhere((t) => t.id == id);
    if (index < 0) return;
    if (index != state.active) activate(index);
    open(state.tabs[index].location);
  }

  void close(String id) {
    final index = state.tabs.indexWhere((t) => t.id == id);
    if (index < 0) return;
    if (state.tabs.length == 1) {
      _set(
        _fresh(AppRoutes.home).copyWith(campaignId: state.campaignId, collapsed: state.collapsed),
      );
      return;
    }
    final tabs = [...state.tabs]..removeAt(index);
    var active = state.active;
    if (index < active || (index == active && active == tabs.length)) active--;
    _set(
      state.copyWith(
        tabs: tabs,
        active: active,
        campaignId: campaignIdOf(tabs[active].location) ?? state.campaignId,
      ),
    );
  }

  void closeOthers(String id) {
    final tab = state.tabs.where((t) => t.id == id).firstOrNull;
    if (tab == null) return;
    _set(state.copyWith(tabs: [tab], active: 0));
  }

  void next() => activate((state.active + 1) % state.tabs.length);

  void previous() => activate((state.active - 1 + state.tabs.length) % state.tabs.length);

  void reorder(int from, int to) {
    if (from == to) return;
    final current = state.current.id;
    final tabs = [...state.tabs];
    tabs.insert(to, tabs.removeAt(from));
    _set(state.copyWith(tabs: tabs, active: tabs.indexWhere((t) => t.id == current)));
  }

  void moved(String id, String location) {
    final index = state.tabs.indexWhere((t) => t.id == id);
    if (index < 0 || state.tabs[index].location == location) return;
    final tabs = [...state.tabs];
    tabs[index] = tabs[index].at(location);
    _set(
      state.copyWith(
        tabs: tabs,
        campaignId: index == state.active ? campaignIdOf(location) ?? state.campaignId : null,
      ),
    );
  }

  void pickCampaign(String id) => _set(state.copyWith(campaignId: id));

  void toggleSidebar() => _set(state.copyWith(collapsed: !state.collapsed));
}

final desktopWorkspaceProvider =
    NotifierProvider.family<DesktopWorkspace, DesktopWorkspaceState, String>(DesktopWorkspace.new);
