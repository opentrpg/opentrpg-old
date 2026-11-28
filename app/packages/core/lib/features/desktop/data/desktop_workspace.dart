import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/storage/local_preferences.dart';

/// Whether this host runs the interface of a computer: a sidebar and tabs
/// around the pages ([DesktopShell]) instead of the bars of the phone. The
/// desktop host (`opentrpg_desktop`) overrides it; Android keeps the phone's.
final desktopUiProvider = Provider<bool>((ref) => false);

/// One open tab: its own router, so its own navigation and the state of its
/// pages; [location] follows where it is.
@immutable
class DesktopTab {
  const DesktopTab({required this.id, required this.location});

  final String id;
  final String location;

  DesktopTab at(String location) => DesktopTab(id: id, location: location);
}

/// The tabs of the desktop, the one in front, the campaign of the sidebar and
/// whether the sidebar is folded to its icons.
@immutable
class DesktopWorkspaceState {
  const DesktopWorkspaceState({
    required this.tabs,
    required this.active,
    this.campaignId,
    this.collapsed = false,
  });

  /// Never empty: closing the last tab opens Campañas.
  final List<DesktopTab> tabs;
  final int active;

  /// The campaign the sidebar shows: the one of the tab in front, or the last
  /// one a tab was in.
  final String? campaignId;
  final bool collapsed;

  DesktopTab get current => tabs[active];

  DesktopWorkspaceState copyWith({
    List<DesktopTab>? tabs,
    int? active,
    String? campaignId,
    bool? collapsed,
  }) => DesktopWorkspaceState(
    tabs: tabs ?? this.tabs,
    active: active ?? this.active,
    campaignId: campaignId ?? this.campaignId,
    collapsed: collapsed ?? this.collapsed,
  );
}

/// Preference key of the desktop of the user [userId] (its tabs survive a
/// restart; each user who signs in on the device has their own).
String desktopWorkspaceKey(String userId) => 'desktop.$userId.workspace';

/// The tabs of the desktop of one user, kept in `shared_preferences`. The
/// shell builds a router per tab and reports where it goes ([moved]).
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
      // A save that cannot be read starts afresh.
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

  /// Brings the tab at [index] to the front.
  void activate(int index) {
    if (index < 0 || index >= state.tabs.length || index == state.active) return;
    _set(
      state.copyWith(
        active: index,
        campaignId: campaignIdOf(state.tabs[index].location) ?? state.campaignId,
      ),
    );
  }

  /// Opens [location] in a new tab beside the one in front (in front too
  /// unless [activate] is false) and returns its id.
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

  /// A copy of the tab [id], beside it, in front.
  void duplicate(String id) {
    final index = state.tabs.indexWhere((t) => t.id == id);
    if (index < 0) return;
    if (index != state.active) activate(index);
    open(state.tabs[index].location);
  }

  /// Closes the tab [id]; the one on its right comes to the front (the one on
  /// its left when it was the last). The last tab closed leaves Campañas.
  void close(String id) {
    final index = state.tabs.indexWhere((t) => t.id == id);
    if (index < 0) return;
    if (state.tabs.length == 1) {
      _set(_fresh(AppRoutes.home).copyWith(campaignId: state.campaignId, collapsed: state.collapsed));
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

  /// Leaves only the tab [id].
  void closeOthers(String id) {
    final tab = state.tabs.where((t) => t.id == id).firstOrNull;
    if (tab == null) return;
    _set(state.copyWith(tabs: [tab], active: 0));
  }

  void next() => activate((state.active + 1) % state.tabs.length);

  void previous() => activate((state.active - 1 + state.tabs.length) % state.tabs.length);

  /// Moves the tab at [from] to [to] (the index once it is out of the list).
  void reorder(int from, int to) {
    if (from == to) return;
    final current = state.current.id;
    final tabs = [...state.tabs];
    tabs.insert(to, tabs.removeAt(from));
    _set(state.copyWith(tabs: tabs, active: tabs.indexWhere((t) => t.id == current)));
  }

  /// The router of the tab [id] went to [location].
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

  /// The sidebar shows the campaign [id].
  void pickCampaign(String id) => _set(state.copyWith(campaignId: id));

  void toggleSidebar() => _set(state.copyWith(collapsed: !state.collapsed));
}

final desktopWorkspaceProvider =
    NotifierProvider.family<DesktopWorkspace, DesktopWorkspaceState, String>(DesktopWorkspace.new);

/// The navigator of the tab in front, for what the app shows over everything
/// (the dialog of an update): written by the shell while it is mounted.
class DesktopNavigatorSlot {
  GlobalKey<NavigatorState>? key;
}

final desktopNavigatorSlotProvider = Provider<DesktopNavigatorSlot>((ref) => DesktopNavigatorSlot());

/// What a page inside a desktop tab can ask of the shell around it.
abstract interface class DesktopTabsHost {
  /// Opens [location]: in the tab in front, or in a new one when [newTab].
  void open(String location, {bool newTab = false});
}

/// Gives the pages of the desktop the [DesktopTabsHost] around them.
class DesktopShellScope extends InheritedWidget {
  const DesktopShellScope({super.key, required this.host, required super.child});

  final DesktopTabsHost host;

  /// The shell around [context]; null on the phone.
  static DesktopTabsHost? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<DesktopShellScope>()?.host;

  @override
  bool updateShouldNotify(DesktopShellScope oldWidget) => oldWidget.host != host;
}

/// Opens [location] from a page: in a new tab when [newTab] on the desktop,
/// otherwise on top of the page (a push, as on the phone).
void openLocation(BuildContext context, String location, {bool newTab = false}) {
  final host = DesktopShellScope.maybeOf(context);
  if (newTab && host != null) {
    host.open(location, newTab: true);
    return;
  }
  context.push(location);
}
