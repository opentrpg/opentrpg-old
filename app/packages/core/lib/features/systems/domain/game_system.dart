import 'system_items.dart';

export 'system_items.dart';

class GameSystem {
  const GameSystem({
    required this.id,
    required this.name,
    this.version = '',
    this.isDefault = false,
    this.items = const SystemItems(),
  });

  factory GameSystem.fromJson(Map<String, dynamic> json) => GameSystem(
    id: json['id'] as String,
    name: json['name'] as String? ?? json['id'] as String,
    version: json['version'] as String? ?? '',
    isDefault: json['isDefault'] as bool? ?? false,
    items: SystemItems.fromJson(json['items']),
  );

  final String id;
  final String name;
  final String version;
  final bool isDefault;
  final SystemItems items;
}

String gameSystemName(
  List<GameSystem>? systems,
  String id, {
  List<GameSystem> fallback = const [],
}) {
  for (final system in [...?systems, ...fallback]) {
    if (system.id == id) return system.name;
  }
  return id;
}
