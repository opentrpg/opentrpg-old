import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable, ProviderOrFamily;
import 'package:go_router/go_router.dart';
import 'package:opentrpg_core/core/catalog/catalog_models.dart';
import 'package:opentrpg_core/core/characters/change_detail.dart';
import 'package:opentrpg_core/core/characters/models.dart';
import 'package:opentrpg_core/core/realtime/realtime_events.dart';
import 'package:opentrpg_core/core/systems/game_system_ui.dart';

final _noTableCharacters = Provider<List<TableCharacter>>((ref) => const []);

mixin StressBasics on GameSystemUi {
  @override
  List<SystemAttribution> get attributions => const [];

  @override
  List<RouteBase> routes(GlobalKey<NavigatorState> rootNavigatorKey) => const [];

  @override
  Widget? pendingActionsCard(BuildContext context, CharacterDetail character) => null;

  @override
  String? pendingActionRoute(CharacterDetail character) => null;

  @override
  List<Widget> sessionCards(BuildContext context, CharacterDetail character) => const [];

  @override
  bool isDown(CharacterDetail character) => false;

  @override
  Widget characterAccent(CharacterDetail character, {required Widget child}) => child;

  @override
  Widget? characterHeadline(CharacterDetail character, {bool compact = false}) => null;

  @override
  List<Widget> characterBadges(CharacterDetail character) => const [];

  @override
  List<Widget> characterActions(
    BuildContext context,
    CharacterDetail character, {
    required bool isDm,
  }) => const [];

  @override
  Widget? notesFacts(CharacterDetail character) => null;

  @override
  Widget? sheetEditorSection(SheetEditorScope scope) => null;

  @override
  Widget? heightWeightRoller(HeightWeightScope scope) => null;

  @override
  Future<void> openCreationWizard(
    BuildContext context,
    String campaignId, {
    String? ownerUserId,
  }) async {}

  @override
  Future<List<CatalogSource>> catalogSources(Ref ref, {String? campaignId}) async => const [];

  @override
  Future<void> openCatalogItem(BuildContext context, String itemId) async {}

  @override
  Widget mapTable(BuildContext context, String campaignId, {required Widget table}) => table;

  @override
  Widget? campaignRulesSection(String campaignId) => null;

  @override
  ProviderListenable<List<TableCharacter>> tableCharacters(String campaignId) => _noTableCharacters;

  @override
  List<ProviderOrFamily> tableProviders(String campaignId) => const [];

  @override
  String rosterSubtitle(CharacterSummary summary) => 'Stress ${summary.raw['stress'] ?? 0}';

  @override
  String? rosterStatus(CharacterSummary summary) => null;

  @override
  ChangeDetail? describeChangeRequest(ChangeRequest request) => null;

  @override
  String? staleScope(String campaignId) => null;

  @override
  void onRealtimeEvent(Ref ref, UnknownCampaignEvent event) {}

  @override
  Future<CampaignEventNotice?> playerNotice(
    UnknownCampaignEvent event, {
    required Future<CharacterDetail?> Function(String characterId) ownCharacter,
  }) async => null;
}
