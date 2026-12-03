import 'package:material_ui/material_ui.dart';

import 'contrast.dart';

@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.obsidian,
    required this.stone,
    required this.stoneRaised,
    required this.bone,
    required this.boneMuted,
    required this.ember,
    required this.arcane,
    required this.moss,
    required this.blood,
    required this.oldGold,
    required this.rune,
  });

  final Color obsidian;

  final Color stone;

  final Color stoneRaised;

  final Color bone;

  final Color boneMuted;

  final Color ember;

  final Color arcane;

  final Color moss;

  final Color blood;

  final Color oldGold;

  final Color rune;

  Color get parchment => obsidian;

  Color get parchmentDeep => stone;

  Color get ink => bone;

  Color get inkMuted => boneMuted;

  Color get gold => oldGold;

  Color get crimson => ember;

  Color get emerald => moss;

  Color get emberText => _readable(ember);

  Color get mossText => _readable(moss);

  Color get bloodText => _readable(blood);

  Color get arcaneText => _readable(arcane);

  Color get oldGoldText => _readable(oldGold);

  Color _readable(Color color) => readableOn(color, [obsidian, stone, stoneRaised], toward: bone);

  static const dark = AppTokens(
    obsidian: Color(0xFF0F0A1C),
    stone: Color(0xFF1A1330),
    stoneRaised: Color(0xFF241B40),
    bone: Color(0xFFF2ECFF),
    boneMuted: Color(0xFFB6AAD6),
    ember: Color(0xFFB77CFF),
    arcane: Color(0xFF6CB8FF),
    moss: Color(0xFF4ED39A),
    blood: Color(0xFFFF5C86),
    oldGold: Color(0xFFF3C55A),
    rune: Color(0xFF3B2E63),
  );

  static const light = AppTokens(
    obsidian: Color(0xFFF3EEFC),
    stone: Color(0xFFE8E0F8),
    stoneRaised: Color(0xFFEEE8FA),
    bone: Color(0xFF1A1030),
    boneMuted: Color(0xFF4E4470),
    ember: Color(0xFF6A2FC4),
    arcane: Color(0xFF1F5FA8),
    moss: Color(0xFF1E7A52),
    blood: Color(0xFFB0234B),
    oldGold: Color(0xFF8A5F00),
    rune: Color(0xFFB6A8DA),
  );

  static AppTokens of(Brightness brightness) => brightness == Brightness.dark ? dark : light;

  @override
  AppTokens copyWith({
    Color? obsidian,
    Color? stone,
    Color? stoneRaised,
    Color? bone,
    Color? boneMuted,
    Color? ember,
    Color? arcane,
    Color? moss,
    Color? blood,
    Color? oldGold,
    Color? rune,
  }) => AppTokens(
    obsidian: obsidian ?? this.obsidian,
    stone: stone ?? this.stone,
    stoneRaised: stoneRaised ?? this.stoneRaised,
    bone: bone ?? this.bone,
    boneMuted: boneMuted ?? this.boneMuted,
    ember: ember ?? this.ember,
    arcane: arcane ?? this.arcane,
    moss: moss ?? this.moss,
    blood: blood ?? this.blood,
    oldGold: oldGold ?? this.oldGold,
    rune: rune ?? this.rune,
  );

  @override
  AppTokens lerp(ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      obsidian: Color.lerp(obsidian, other.obsidian, t)!,
      stone: Color.lerp(stone, other.stone, t)!,
      stoneRaised: Color.lerp(stoneRaised, other.stoneRaised, t)!,
      bone: Color.lerp(bone, other.bone, t)!,
      boneMuted: Color.lerp(boneMuted, other.boneMuted, t)!,
      ember: Color.lerp(ember, other.ember, t)!,
      arcane: Color.lerp(arcane, other.arcane, t)!,
      moss: Color.lerp(moss, other.moss, t)!,
      blood: Color.lerp(blood, other.blood, t)!,
      oldGold: Color.lerp(oldGold, other.oldGold, t)!,
      rune: Color.lerp(rune, other.rune, t)!,
    );
  }
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens {
    final theme = Theme.of(this);
    return theme.extension<AppTokens>() ?? AppTokens.of(theme.brightness);
  }
}
