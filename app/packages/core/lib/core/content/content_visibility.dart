import '../../l10n/core_localizations.dart';

enum ContentVisibility {
  players('Players', 'Jugadores'),
  dmOnly('DmOnly', 'Solo DM');

  const ContentVisibility(this.apiValue, this.label);

  final String apiValue;

  final String label;

  String text(CoreLocalizations l10n, String gm) => switch (this) {
    players => l10n.contentVisibilityPlayers,
    dmOnly => l10n.contentVisibilityDmOnly(gm),
  };

  static ContentVisibility fromApi(Object? value) => ContentVisibility.values.firstWhere(
    (v) => v.apiValue.toLowerCase() == value.toString().toLowerCase(),
    orElse: () => ContentVisibility.players,
  );

  bool get isDmOnly => this == ContentVisibility.dmOnly;
}
