const defaultGameSystemId = 'dnd5e';

class GameSystem {
  const GameSystem({
    required this.id,
    required this.name,
    this.version = '',
    this.isDefault = false,
  });

  factory GameSystem.fromJson(Map<String, dynamic> json) => GameSystem(
    id: json['id'] as String,
    name: json['name'] as String? ?? json['id'] as String,
    version: json['version'] as String? ?? '',
    isDefault: json['isDefault'] as bool? ?? false,
  );

  final String id;
  final String name;
  final String version;
  final bool isDefault;
}

const fallbackGameSystems = [
  GameSystem(id: defaultGameSystemId, name: 'Dungeons & Dragons 5e', isDefault: true),
];

String gameSystemName(List<GameSystem>? systems, String id) {
  for (final system in [...?systems, ...fallbackGameSystems]) {
    if (system.id == id) return system.name;
  }
  return id;
}
