import '../../systems/domain/game_system.dart';
import 'campaign_models.dart';

const defaultCampaignTimeZone = 'UTC';

const defaultReminderOffsets = <int>[1440, 120];

class CampaignDetail {
  const CampaignDetail({
    required this.id,
    required this.name,
    required this.description,
    required this.ownerId,
    required this.ownerDisplayName,
    required this.myRole,
    required this.members,
    required this.createdAt,
    required this.updatedAt,
    this.timeZoneId = defaultCampaignTimeZone,
    this.reminderOffsetsMinutes = defaultReminderOffsets,
    this.playersCanTakeFromStash = false,
    this.systemId = defaultGameSystemId,
  });

  factory CampaignDetail.fromJson(Map<String, dynamic> json) => CampaignDetail(
    id: json['id'] as String,
    name: json['name'] as String,
    description: json['description'] as String? ?? '',
    ownerId: json['ownerId'] as String,
    ownerDisplayName: json['ownerDisplayName'] as String,
    myRole: CampaignRole.fromApi(json['myRole'] as String),
    members: (json['members'] as List<dynamic>)
        .map((e) => Member.fromJson(e as Map<String, dynamic>))
        .toList(),
    createdAt: DateTime.parse(json['createdAt'] as String),
    updatedAt: DateTime.parse(json['updatedAt'] as String),
    timeZoneId: json['timeZoneId'] as String? ?? defaultCampaignTimeZone,
    reminderOffsetsMinutes: [
      for (final o in (json['reminderOffsetsMinutes'] as List<dynamic>? ?? defaultReminderOffsets))
        (o as num).toInt(),
    ],
    playersCanTakeFromStash: json['playersCanTakeFromStash'] as bool? ?? false,
    systemId: json['systemId'] as String? ?? defaultGameSystemId,
  );

  final String id;
  final String name;
  final String description;
  final String ownerId;
  final String ownerDisplayName;
  final CampaignRole myRole;
  final List<Member> members;
  final DateTime createdAt;
  final DateTime updatedAt;

  final String timeZoneId;

  final List<int> reminderOffsetsMinutes;

  final bool playersCanTakeFromStash;

  final String systemId;

  CampaignDetail copyWith({
    String? name,
    String? description,
    String? ownerId,
    String? ownerDisplayName,
    CampaignRole? myRole,
    List<Member>? members,
    String? timeZoneId,
    List<int>? reminderOffsetsMinutes,
    bool? playersCanTakeFromStash,
  }) => CampaignDetail(
    id: id,
    name: name ?? this.name,
    description: description ?? this.description,
    ownerId: ownerId ?? this.ownerId,
    ownerDisplayName: ownerDisplayName ?? this.ownerDisplayName,
    myRole: myRole ?? this.myRole,
    members: members ?? this.members,
    createdAt: createdAt,
    updatedAt: updatedAt,
    timeZoneId: timeZoneId ?? this.timeZoneId,
    reminderOffsetsMinutes: reminderOffsetsMinutes ?? this.reminderOffsetsMinutes,
    playersCanTakeFromStash: playersCanTakeFromStash ?? this.playersCanTakeFromStash,
    systemId: systemId,
  );
}
