import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CompendiumSearch extends Notifier<String> {
  CompendiumSearch(this.campaignId);

  final String? campaignId;

  @override
  String build() => '';

  void set(String value) => state = value.trim();
}

final compendiumSearchProvider = NotifierProvider.autoDispose
    .family<CompendiumSearch, String, String?>(CompendiumSearch.new);

@immutable
class CompendiumFilter {
  const CompendiumFilter({this.campaignOnly = false, this.source});

  final bool campaignOnly;
  final String? source;

  bool matchesSource(String? itemSource) {
    final wanted = source;
    if (wanted == null) return true;
    return (itemSource == null || itemSource.isEmpty ? 'srd' : itemSource) == wanted;
  }

  @override
  bool operator ==(Object other) =>
      other is CompendiumFilter && other.campaignOnly == campaignOnly && other.source == source;

  @override
  int get hashCode => Object.hash(campaignOnly, source);
}

class CompendiumFilterController extends Notifier<CompendiumFilter> {
  CompendiumFilterController(this.campaignId);

  final String? campaignId;

  @override
  CompendiumFilter build() => CompendiumFilter(campaignOnly: campaignId != null);

  void setCampaignOnly(bool value) =>
      state = CompendiumFilter(campaignOnly: campaignId != null && value, source: state.source);

  void setSource(String? source) =>
      state = CompendiumFilter(campaignOnly: state.campaignOnly, source: source);
}

final compendiumFilterProvider = NotifierProvider.autoDispose
    .family<CompendiumFilterController, CompendiumFilter, String?>(CompendiumFilterController.new);

final compendiumCatalogCampaignProvider = Provider.autoDispose.family<String?, String?>(
  (ref, pageCampaignId) =>
      ref.watch(compendiumFilterProvider(pageCampaignId).select((f) => f.campaignOnly))
      ? pageCampaignId
      : null,
);

class CompendiumScope extends InheritedWidget {
  const CompendiumScope({super.key, required this.campaignId, required super.child});

  final String? campaignId;

  static String? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CompendiumScope>()?.campaignId;

  @override
  bool updateShouldNotify(CompendiumScope oldWidget) => oldWidget.campaignId != campaignId;
}
