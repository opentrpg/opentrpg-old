class CombatantEntity {
  const CombatantEntity({
    required this.id,
    required this.name,
    this.armorClass,
    this.hitPointsCurrent = 0,
    this.hitPointsMax = 0,
    this.cover = false,
  });

  static CombatantEntity? maybeFromJson(Object? raw) {
    if (raw is! Map) return null;
    int? number(Object? value) => value is num ? value.toInt() : null;
    final id = raw['id']?.toString() ?? '';
    if (id.isEmpty) return null;
    return CombatantEntity(
      id: id,
      name: raw['name']?.toString() ?? '',
      armorClass: number(raw['armorClass']),
      hitPointsCurrent: number(raw['hitPointsCurrent']) ?? 0,
      hitPointsMax: number(raw['hitPointsMax']) ?? 0,
      cover: raw['cover'] == true,
    );
  }

  final String id;
  final String name;
  final int? armorClass;
  final int hitPointsCurrent;
  final int hitPointsMax;
  final bool cover;
}
