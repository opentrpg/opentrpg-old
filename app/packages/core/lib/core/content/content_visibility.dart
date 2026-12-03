import '../../l10n/core_localizations.dart';

enum ContentVisibility {
  players('Players'),
  dmOnly('DmOnly');

  const ContentVisibility(this.apiValue);

  final String apiValue;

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
