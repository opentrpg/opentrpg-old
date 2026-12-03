enum HpChangeKind { damage, heal, temporary }

class HpEntry {
  const HpEntry(this.kind, this.amount);

  final HpChangeKind kind;
  final int amount;

  @override
  bool operator ==(Object other) =>
      other is HpEntry && other.kind == kind && other.amount == amount;

  @override
  int get hashCode => Object.hash(kind, amount);

  @override
  String toString() => '${kind.name} $amount';
}

const maxHpAmount = 999;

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
  if (kind == null) return null;
  return HpEntry(fallback != null && sign != null && fallback != kind ? fallback : kind, amount);
}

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
