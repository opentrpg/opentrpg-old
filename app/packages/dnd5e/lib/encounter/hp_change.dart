/// What a hit point entry does.
enum HpChangeKind {
  damage('Daño'),
  heal('Curar'),
  temporary('Temporal');

  const HpChangeKind(this.label);

  final String label;
}

/// A parsed hit point entry: "-7" is damage, "+5" healing and "t8" temporary
/// hit points.
class HpEntry {
  const HpEntry(this.kind, this.amount);

  final HpChangeKind kind;
  final int amount;

  @override
  bool operator ==(Object other) => other is HpEntry && other.kind == kind && other.amount == amount;

  @override
  int get hashCode => Object.hash(kind, amount);

  @override
  String toString() => '${kind.name} $amount';
}

/// Largest amount the field accepts (the server takes up to 999).
const maxHpAmount = 999;

/// Parses the "Cambio de vida" field: "-7" (or "−7") damage, "+5" healing and
/// "t8" (or "t+8", "+t8") temporary hit points. A bare number takes [fallback]
/// (the button pressed), or is null without one. Spaces are ignored; zero,
/// anything else or more than [maxHpAmount] is null.
HpEntry? parseHpEntry(String text, {HpChangeKind? fallback}) {
  final clean = text.replaceAll(RegExp(r'\s+'), '').replaceAll('−', '-').toLowerCase();
  final match = RegExp(r'^(\+?t\+?|-|\+)?(\d{1,4})$').firstMatch(clean);
  if (match == null) return null;
  final amount = int.parse(match.group(2)!);
  if (amount <= 0 || amount > maxHpAmount) return null;
  final sign = match.group(1);
  final kind = switch (sign) {
    '-' => HpChangeKind.damage,
    '+' => HpChangeKind.heal,
    null => fallback,
    _ => HpChangeKind.temporary,
  };
  // A sign wins over the button, except when they disagree (then the button is
  // the explicit choice of the DM).
  if (kind == null) return null;
  return HpEntry(fallback != null && sign != null && fallback != kind ? fallback : kind, amount);
}

/// The vitals of a combatant after [entry], with the 5e rules: damage takes the
/// temporary hit points first and stops at 0; healing stops at [max] and never
/// restores temporary hit points; temporary hit points do not stack (the
/// higher stays). Used to describe the change before the server answers.
({int current, int temporary}) applyHpEntry({
  required int current,
  required int temporary,
  required int max,
  required HpEntry entry,
}) {
  switch (entry.kind) {
    case HpChangeKind.damage:
      final absorbed = entry.amount < temporary ? entry.amount : temporary;
      final rest = entry.amount - absorbed;
      final left = current - rest;
      return (current: left < 0 ? 0 : left, temporary: temporary - absorbed);
    case HpChangeKind.heal:
      final healed = current + entry.amount;
      return (current: healed > max ? max : healed, temporary: temporary);
    case HpChangeKind.temporary:
      return (current: current, temporary: entry.amount > temporary ? entry.amount : temporary);
  }
}
