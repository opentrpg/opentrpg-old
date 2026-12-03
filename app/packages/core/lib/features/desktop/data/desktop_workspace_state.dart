import 'package:flutter/widgets.dart';

@immutable
class DesktopTab {
  const DesktopTab({required this.id, required this.location});

  final String id;
  final String location;

  DesktopTab at(String location) => DesktopTab(id: id, location: location);
}

@immutable
class DesktopWorkspaceState {
  const DesktopWorkspaceState({
    required this.tabs,
    required this.active,
    this.campaignId,
    this.collapsed = false,
  });

  final List<DesktopTab> tabs;
  final int active;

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
