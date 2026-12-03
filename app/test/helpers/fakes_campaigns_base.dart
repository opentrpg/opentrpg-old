import 'package:opentrpg_core/features/campaigns/data/campaigns_repository.dart';
import 'package:opentrpg_core/features/campaigns/domain/campaign_models.dart';
import 'package:opentrpg_core/features/systems/domain/game_system.dart';

import 'fakes_auth.dart';

Member makeMember({
  String userId = 'u1',
  String displayName = 'Usuario Demo',
  String? email,
  CampaignRole role = CampaignRole.player,
}) => Member(
  userId: userId,
  displayName: displayName,
  email: email ?? '$userId@example.com',
  role: role,
  joinedAt: DateTime.utc(2026, 1, 1),
);

CampaignDetail makeCampaign({
  String id = 'c1',
  String name = 'La Mina Perdida',
  String description = 'Una aventura para niveles 1 a 3.',
  CampaignRole myRole = CampaignRole.owner,
  List<Member>? members,
  String timeZoneId = 'Europe/Madrid',
  List<int> reminderOffsetsMinutes = const [1440, 120],
  bool playersCanTakeFromStash = false,
  String systemId = defaultGameSystemId,
}) {
  final list =
      members ??
      [
        makeMember(userId: 'u1', displayName: 'Usuario Demo', role: myRole),
        if (myRole != CampaignRole.owner)
          makeMember(userId: 'owner', displayName: 'Dueña Demo', role: CampaignRole.owner),
        makeMember(userId: 'p2', displayName: 'Beto', role: CampaignRole.player),
      ];
  final owner = list.firstWhere((m) => m.role.isOwner);
  return CampaignDetail(
    id: id,
    name: name,
    description: description,
    ownerId: owner.userId,
    ownerDisplayName: owner.displayName,
    myRole: myRole,
    members: list,
    createdAt: DateTime.utc(2026, 1, 1),
    updatedAt: DateTime.utc(2026, 1, 1),
    timeZoneId: timeZoneId,
    reminderOffsetsMinutes: reminderOffsetsMinutes,
    playersCanTakeFromStash: playersCanTakeFromStash,
    systemId: systemId,
  );
}

abstract class FakeCampaignsBase implements CampaignsRepository {
  FakeCampaignsBase({
    List<CampaignDetail>? campaigns,
    this.directory = const [],
    this.currentUserId = 'u1',
  }) : campaigns = [...?campaigns];

  final List<CampaignDetail> campaigns;

  final List<UserSummary> directory;
  final String currentUserId;
  Object? error;
  final List<String> searches = [];

  void fail() {
    if (error != null) throw error!;
  }

  int indexOf(String id) => campaigns.indexWhere((c) => c.id == id);

  CampaignDetail byId(String id) {
    final index = indexOf(id);
    if (index < 0) throw dioError(404);
    return campaigns[index];
  }

  @override
  Future<List<CampaignSummary>> list() async {
    fail();
    return [
      for (final c in campaigns)
        CampaignSummary(
          id: c.id,
          name: c.name,
          description: c.description,
          ownerId: c.ownerId,
          ownerDisplayName: c.ownerDisplayName,
          myRole: c.myRole,
          memberCount: c.members.length,
          createdAt: c.createdAt,
          systemId: c.systemId,
        ),
    ];
  }

  final List<String?> createdSystemIds = [];

  @override
  Future<CampaignDetail> create({
    required String name,
    required String description,
    String? systemId,
  }) async {
    fail();
    createdSystemIds.add(systemId);
    final created = makeCampaign(
      id: 'c${campaigns.length + 1}',
      name: name,
      description: description,
      members: [makeMember(userId: currentUserId, role: CampaignRole.owner)],
      systemId: systemId ?? defaultGameSystemId,
    );
    campaigns.add(created);
    return created;
  }

  @override
  Future<CampaignDetail> get(String id) async {
    fail();
    return byId(id);
  }

  @override
  Future<CampaignDetail> update(String id, {String? name, String? description}) async {
    fail();
    final updated = byId(id).copyWith(name: name, description: description);
    campaigns[indexOf(id)] = updated;
    return updated;
  }

  @override
  Future<CampaignDetail> updateSettings(
    String id, {
    String? timeZoneId,
    List<int>? reminderOffsetsMinutes,
    bool? playersCanTakeFromStash,
  }) async {
    fail();
    final updated = byId(id).copyWith(
      timeZoneId: timeZoneId,
      reminderOffsetsMinutes: reminderOffsetsMinutes,
      playersCanTakeFromStash: playersCanTakeFromStash,
    );
    campaigns[indexOf(id)] = updated;
    return updated;
  }

  @override
  Future<void> delete(String id) async {
    fail();
    campaigns.removeAt(indexOf(id));
  }

  @override
  Future<List<Member>> members(String id) async {
    fail();
    return byId(id).members;
  }
}
