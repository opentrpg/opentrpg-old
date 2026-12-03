import 'panel_effects.dart';

final _dice = RegExp(r'^\s*(\d+)\s*d\s*(\d+)\s*$', caseSensitive: false);

({int count, int sides})? _parse(String? text) {
  final match = text == null ? null : _dice.firstMatch(text);
  if (match == null) return null;
  return (count: int.parse(match.group(1)!), sides: int.parse(match.group(2)!));
}

String slotDiceDamage(
  PanelEffect effect,
  int slotLevel, {
  bool bonus = false,
  bool critical = false,
}) {
  final base = _parse(effect.baseDice);
  final step = _parse(effect.dicePerLevel);
  if (base == null) return effect.baseDice ?? '';
  final cap = effect.cap ?? 1 << 30;
  var count = base.count + (step?.count ?? 0) * (slotLevel - 1);
  if (count > cap) count = cap;
  final extra = bonus ? _parse(effect.bonusVs) : null;
  final factor = critical ? 2 : 1;
  if (extra == null) return '${count * factor}d${base.sides}';
  if (extra.sides == base.sides) return '${(count + extra.count) * factor}d${base.sides}';
  return '${count * factor}d${base.sides}+${extra.count * factor}d${extra.sides}';
}
