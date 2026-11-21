import 'package:flutter/material.dart';

import 'tokens.dart';

/// Resin dice sets of the "Personalización" screen. Each one fills every
/// [AppTokens] role in a dark and a light variant; the theme mode picks the
/// variant. Semantic roles keep their meaning in every set: [AppTokens.moss]
/// is healing, [AppTokens.blood] damage, [AppTokens.arcane] magic and
/// [AppTokens.oldGold] the glitter that marks a turn or what everyone sees.
///
/// The enum keys come from the first identity and stay so the stored choice
/// of every user still resolves.
///
/// Every variant is checked by a test: [AppTokens.bone] and
/// [AppTokens.boneMuted] reach WCAG AA on the three surfaces and the button
/// text reaches it on [AppTokens.ember].
enum AppPalette {
  /// Violet nebula resin with gold glitter (the default).
  ember(
    'Nebulosa',
    'Resina violeta de nebulosa con purpurina dorada.',
    dark: AppTokens.dark,
    light: AppTokens.light,
  ),

  /// Black resin with silver veins: the quiet set, still violet-tinted.
  graphite(
    'Ónix',
    'Resina negra con vetas plateadas. La más sobria.',
    dark: AppTokens(
      obsidian: Color(0xFF0C0C10),
      stone: Color(0xFF17171D),
      stoneRaised: Color(0xFF202028),
      bone: Color(0xFFEDEDF3),
      boneMuted: Color(0xFFA9A9B6),
      ember: Color(0xFFD9D3FF),
      arcane: Color(0xFF9C95E6),
      moss: Color(0xFF7FC79A),
      blood: Color(0xFFF07A8A),
      oldGold: Color(0xFFCFC6A4),
      rune: Color(0xFF35353F),
    ),
    light: AppTokens(
      obsidian: Color(0xFFECECF1),
      stone: Color(0xFFE0E0E7),
      stoneRaised: Color(0xFFE6E6EC),
      bone: Color(0xFF111116),
      boneMuted: Color(0xFF47475A),
      ember: Color(0xFF3F3A80),
      arcane: Color(0xFF4A43A0),
      moss: Color(0xFF2C6B44),
      blood: Color(0xFFA3283C),
      oldGold: Color(0xFF6B5F2E),
      rune: Color(0xFFA7A7B6),
    ),
  ),

  /// Honey resin with golden inclusions.
  gold(
    'Ámbar',
    'Resina de miel con inclusiones doradas.',
    dark: AppTokens(
      obsidian: Color(0xFF140D04),
      stone: Color(0xFF231708),
      stoneRaised: Color(0xFF2E1F0C),
      bone: Color(0xFFFFF3DC),
      boneMuted: Color(0xFFD4BB8E),
      ember: Color(0xFFFFB547),
      arcane: Color(0xFFA98BFF),
      moss: Color(0xFF8CD66A),
      blood: Color(0xFFFF6B57),
      oldGold: Color(0xFFFFE08A),
      rune: Color(0xFF4A3516),
    ),
    light: AppTokens(
      obsidian: Color(0xFFFBF3E2),
      stone: Color(0xFFF2E5C8),
      stoneRaised: Color(0xFFF6ECD5),
      bone: Color(0xFF221605),
      boneMuted: Color(0xFF5E4520),
      ember: Color(0xFF8A4E00),
      arcane: Color(0xFF5B44B0),
      moss: Color(0xFF3A6B1E),
      blood: Color(0xFFA8291C),
      oldGold: Color(0xFF7A5600),
      rune: Color(0xFFC9B184),
    ),
  ),

  /// Deep-sea green with gold glints.
  forest(
    'Abismo',
    'Verde de las profundidades con destellos de oro.',
    dark: AppTokens(
      obsidian: Color(0xFF071513),
      stone: Color(0xFF0F2420),
      stoneRaised: Color(0xFF15302B),
      bone: Color(0xFFE4FBF4),
      boneMuted: Color(0xFF9DC4B9),
      ember: Color(0xFF3FE0B0),
      arcane: Color(0xFF8FA6FF),
      moss: Color(0xFF7EE07A),
      blood: Color(0xFFFF6B6B),
      oldGold: Color(0xFFE8C766),
      rune: Color(0xFF22463F),
    ),
    light: AppTokens(
      obsidian: Color(0xFFEAF6F2),
      stone: Color(0xFFDCEDE7),
      stoneRaised: Color(0xFFE3F2ED),
      bone: Color(0xFF0B211C),
      boneMuted: Color(0xFF3E5E56),
      ember: Color(0xFF0B6E55),
      arcane: Color(0xFF3C4FB0),
      moss: Color(0xFF2E6E2A),
      blood: Color(0xFFA8262C),
      oldGold: Color(0xFF6E5300),
      rune: Color(0xFF9FC4B9),
    ),
  ),

  /// Ice blue with lilac swirls.
  arcane(
    'Glaciar',
    'Azul hielo con remolinos lilas.',
    dark: AppTokens(
      obsidian: Color(0xFF06101C),
      stone: Color(0xFF0D1C30),
      stoneRaised: Color(0xFF13263F),
      bone: Color(0xFFE9F4FF),
      boneMuted: Color(0xFFA3BCD8),
      ember: Color(0xFF7FD0FF),
      arcane: Color(0xFFC59BFF),
      moss: Color(0xFF6FDBA5),
      blood: Color(0xFFFF6F8A),
      oldGold: Color(0xFFE9D8A6),
      rune: Color(0xFF23395A),
    ),
    light: AppTokens(
      obsidian: Color(0xFFEDF4FC),
      stone: Color(0xFFDDE8F6),
      stoneRaised: Color(0xFFE5EEF9),
      bone: Color(0xFF0A1626),
      boneMuted: Color(0xFF3E5370),
      ember: Color(0xFF0D5A94),
      arcane: Color(0xFF6A3FB8),
      moss: Color(0xFF1D6B48),
      blood: Color(0xFFA8263F),
      oldGold: Color(0xFF6B5A1E),
      rune: Color(0xFFA6BBD6),
    ),
  ),

  /// Crimson with embers and gold glitter.
  blood(
    'Sangre de dragón',
    'Carmesí con brasas y purpurina dorada.',
    dark: AppTokens(
      obsidian: Color(0xFF16070B),
      stone: Color(0xFF260E15),
      stoneRaised: Color(0xFF32141D),
      bone: Color(0xFFFFEDEE),
      boneMuted: Color(0xFFD0A7AE),
      ember: Color(0xFFFF5577),
      arcane: Color(0xFFB48CFF),
      moss: Color(0xFF6FD48C),
      blood: Color(0xFFFF8C42),
      oldGold: Color(0xFFFFD36B),
      rune: Color(0xFF4E2230),
    ),
    light: AppTokens(
      obsidian: Color(0xFFFBEEF0),
      stone: Color(0xFFF3DDE1),
      stoneRaised: Color(0xFFF7E6E9),
      bone: Color(0xFF24080F),
      boneMuted: Color(0xFF623F47),
      ember: Color(0xFFA3122F),
      arcane: Color(0xFF5E3FB0),
      moss: Color(0xFF2C6B3C),
      blood: Color(0xFF9A3A00),
      oldGold: Color(0xFF7A5600),
      rune: Color(0xFFD2AAB3),
    ),
  );

  const AppPalette(this.label, this.description, {required this.dark, required this.light});

  /// Name shown on the Personalización screen.
  final String label;

  /// One-line description shown under the [label].
  final String description;

  final AppTokens dark;
  final AppTokens light;

  /// The variant of this palette for [brightness].
  AppTokens tokens(Brightness brightness) => brightness == Brightness.dark ? dark : light;

  /// Whether class accents are recommended with this set (the sober one
  /// avoids extra colour on purpose).
  bool get recommendsClassColors => this != graphite;
}
