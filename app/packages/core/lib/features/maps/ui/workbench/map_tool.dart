import '../../../../l10n/core_localizations.dart';

enum MapTool {
  move,
  pin,
  reveal,
  cover;

  String labelIn(CoreLocalizations l10n) => switch (this) {
    move => l10n.mapsToolMove,
    pin => l10n.mapsToolPin,
    reveal => l10n.mapsToolReveal,
    cover => l10n.mapsToolCover,
  };

  bool get paintsFog => this == reveal || this == cover;
}

enum FogSaveStatus { idle, pending, saving, saved }

enum FogShape { rectangle, brush }
