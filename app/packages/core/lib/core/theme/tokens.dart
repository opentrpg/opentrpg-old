import 'package:material_ui/material_ui.dart';

import 'contrast.dart';
import 'meanings.dart';

export 'meanings.dart';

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
    required this.edge,
  });

  const AppTokens.forDark({
    required this.obsidian,
    required this.stone,
    required this.stoneRaised,
    required this.bone,
    required this.boneMuted,
    required this.ember,
    required this.rune,
    required this.edge,
  }) : blood = AppMeanings.bloodDark,
       moss = AppMeanings.mossDark,
       arcane = AppMeanings.arcaneDark,
       oldGold = AppMeanings.oldGoldDark;

  const AppTokens.forLight({
    required this.obsidian,
    required this.stone,
    required this.stoneRaised,
    required this.bone,
    required this.boneMuted,
    required this.ember,
    required this.rune,
    required this.edge,
  }) : blood = AppMeanings.bloodLight,
       moss = AppMeanings.mossLight,
       arcane = AppMeanings.arcaneLight,
       oldGold = AppMeanings.oldGoldLight;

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

  final Color edge;

  Color get emberText => _readable(ember);

  Color get mossText => _readable(moss);

  Color get bloodText => _readable(blood);

  Color get arcaneText => _readable(arcane);

  Color get oldGoldText => _readable(oldGold);

  Color _readable(Color color) => readableOn(color, [obsidian, stone, stoneRaised], toward: bone);

  static const dark = AppTokens.forDark(
    obsidian: Color(0xFF100D18),
    stone: Color(0xFF1A1724),
    stoneRaised: Color(0xFF23212D),
    bone: Color(0xFFEFEDF4),
    boneMuted: Color(0xFFB5B2C0),
    ember: Color(0xFFBD9FF2),
    rune: Color(0xFF3B3845),
    edge: Color(0xFF757280),
  );

  static const light = AppTokens.forLight(
    obsidian: Color(0xFFF7F6FC),
    stone: Color(0xFFEFEDF5),
    stoneRaised: Color(0xFFFCFBFE),
    bone: Color(0xFF1B1924),
    boneMuted: Color(0xFF565361),
    ember: Color(0xFF664893),
    rune: Color(0xFFCBC9D2),
    edge: Color(0xFF817E8C),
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
    Color? edge,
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
    edge: edge ?? this.edge,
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
      edge: Color.lerp(edge, other.edge, t)!,
    );
  }
}

extension AppTokensContext on BuildContext {
  AppTokens get tokens {
    final theme = Theme.of(this);
    return theme.extension<AppTokens>() ?? AppTokens.of(theme.brightness);
  }
}
