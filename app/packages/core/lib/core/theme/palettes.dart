import 'package:material_ui/material_ui.dart';

import 'tokens.dart';

export 'palette_labels.dart';

enum AppPalette {
  ember(dark: AppTokens.dark, light: AppTokens.light),

  graphite(
    dark: AppTokens.forDark(
      obsidian: Color(0xFF0F0F11),
      stone: Color(0xFF19191B),
      stoneRaised: Color(0xFF222324),
      bone: Color(0xFFEEEEEF),
      boneMuted: Color(0xFFB3B4B6),
      ember: Color(0xFFCACED6),
      rune: Color(0xFF3A3A3C),
      edge: Color(0xFF747476),
    ),
    light: AppTokens.forLight(
      obsidian: Color(0xFFF6F7F7),
      stone: Color(0xFFEEEEEF),
      stoneRaised: Color(0xFFFBFCFC),
      bone: Color(0xFF1A1B1C),
      boneMuted: Color(0xFF545557),
      ember: Color(0xFF525A72),
      rune: Color(0xFFCACACC),
      edge: Color(0xFF7F8082),
    ),
  ),

  gold(
    dark: AppTokens.forDark(
      obsidian: Color(0xFF160E05),
      stone: Color(0xFF21170D),
      stoneRaised: Color(0xFF2A2116),
      bone: Color(0xFFF2EEE8),
      boneMuted: Color(0xFFBDB2A7),
      ember: Color(0xFFE79E6B),
      rune: Color(0xFF42392E),
      edge: Color(0xFF7D7267),
    ),
    light: AppTokens.forLight(
      obsidian: Color(0xFFFAF6F1),
      stone: Color(0xFFF3EDE7),
      stoneRaised: Color(0xFFFEFBF9),
      bone: Color(0xFF21190F),
      boneMuted: Color(0xFF5D5348),
      ember: Color(0xFF88470D),
      rune: Color(0xFFD0C9C1),
      edge: Color(0xFF897E72),
    ),
  ),

  forest(
    dark: AppTokens.forDark(
      obsidian: Color(0xFF041310),
      stone: Color(0xFF0C1D1A),
      stoneRaised: Color(0xFF152723),
      bone: Color(0xFFE9F0EF),
      boneMuted: Color(0xFFA7B9B5),
      ember: Color(0xFF5FC6B3),
      rune: Color(0xFF2E3E3B),
      edge: Color(0xFF677975),
    ),
    light: AppTokens.forLight(
      obsidian: Color(0xFFF2F9F7),
      stone: Color(0xFFE7F1EF),
      stoneRaised: Color(0xFFF9FDFC),
      bone: Color(0xFF0F1E1B),
      boneMuted: Color(0xFF485956),
      ember: Color(0xFF006A5D),
      rune: Color(0xFFC2CDCB),
      edge: Color(0xFF738581),
    ),
  ),

  arcane(
    dark: AppTokens.forDark(
      obsidian: Color(0xFF04111C),
      stone: Color(0xFF0A1B29),
      stoneRaised: Color(0xFF142533),
      bone: Color(0xFFE8F0F7),
      boneMuted: Color(0xFFA6B7C6),
      ember: Color(0xFFA1D8E6),
      rune: Color(0xFF2C3C4A),
      edge: Color(0xFF657786),
    ),
    light: AppTokens.forLight(
      obsidian: Color(0xFFF1F8FE),
      stone: Color(0xFFE6F0F9),
      stoneRaised: Color(0xFFF9FCFF),
      bone: Color(0xFF0D1C28),
      boneMuted: Color(0xFF475766),
      ember: Color(0xFF2E6370),
      rune: Color(0xFFC1CCD7),
      edge: Color(0xFF718392),
    ),
  ),

  blood(
    dark: AppTokens.forDark(
      obsidian: Color(0xFF180B0D),
      stone: Color(0xFF231517),
      stoneRaised: Color(0xFF2D1E20),
      bone: Color(0xFFF4ECED),
      boneMuted: Color(0xFFC0AFB1),
      ember: Color(0xFFF18DB5),
      rune: Color(0xFF453638),
      edge: Color(0xFF816F71),
    ),
    light: AppTokens.forLight(
      obsidian: Color(0xFFFCF5F5),
      stone: Color(0xFFF6ECED),
      stoneRaised: Color(0xFFFFFBFB),
      bone: Color(0xFF241618),
      boneMuted: Color(0xFF615052),
      ember: Color(0xFF90355E),
      rune: Color(0xFFD3C7C8),
      edge: Color(0xFF8D7B7D),
    ),
  );

  const AppPalette({required this.dark, required this.light});

  final AppTokens dark;
  final AppTokens light;

  AppTokens tokens(Brightness brightness) => brightness == Brightness.dark ? dark : light;
}
