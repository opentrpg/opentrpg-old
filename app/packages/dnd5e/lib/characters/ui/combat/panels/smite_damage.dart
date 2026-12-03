import 'critical_damage_roll.dart';

class SmiteSlot {
  const SmiteSlot({required this.level, required this.available, required this.dice});

  final int level;
  final int available;
  final String dice;
}

String smiteDice(Object? raw) {
  if (raw is num) return '${raw.toInt()}d8';
  final text = '$raw'.trim();
  return RegExp(r'^\d+$').hasMatch(text) ? '${text}d8' : text;
}

const smiteMaxSlotDice = 5;

const smiteMaxDice = 6;

String smiteDamage(String base, {bool againstUndead = false, bool critical = false}) {
  final match = RegExp(r'^\s*(\d+)\s*d\s*8\s*$', caseSensitive: false).firstMatch(base);
  if (match == null) {
    final extra = againstUndead ? '$base+1d8' : base;
    return criticalDamage(extra, critical: critical);
  }
  var count = int.parse(match.group(1)!);
  if (count > smiteMaxSlotDice) count = smiteMaxSlotDice;
  if (againstUndead) count = count + 1 > smiteMaxDice ? smiteMaxDice : count + 1;
  if (critical) count *= 2;
  return '${count}d8';
}
