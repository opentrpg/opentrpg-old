import '../../../l10n/core_localizations.dart';

enum LoreCategory {
  world('World'),
  region('Region'),
  place('Place'),
  npc('Npc'),
  faction('Faction'),
  event('Event'),
  quest('Quest'),
  note('Note'),
  other('Other');

  const LoreCategory(this.apiValue);

  final String apiValue;

  String labelIn(CoreLocalizations l10n) => switch (this) {
    world => l10n.loreCategoryWorld,
    region => l10n.loreCategoryRegion,
    place => l10n.loreCategoryPlace,
    npc => l10n.loreCategoryNpc,
    faction => l10n.loreCategoryFaction,
    event => l10n.loreCategoryEvent,
    quest => l10n.loreCategoryQuest,
    note => l10n.loreCategoryNote,
    other => l10n.loreCategoryOther,
  };

  static LoreCategory fromApi(Object? value) => LoreCategory.values.firstWhere(
    (c) => c.apiValue.toLowerCase() == value.toString().toLowerCase(),
    orElse: () => LoreCategory.other,
  );
}
