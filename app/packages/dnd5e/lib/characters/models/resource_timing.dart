import '../../l10n/dnd5e_l10n.dart';
import 'json_support.dart';

enum ResourceTiming {
  any('Any'),
  outOfTurn('OutOfTurn'),
  reaction('Reaction');

  const ResourceTiming(this.apiValue);
  final String apiValue;
  bool get betweenTurns => this != any;
  String? labelOf(Dnd5eLocalizations l) => switch (this) {
    any => null,
    outOfTurn => l.resourceTimingOutOfTurn,
    reaction => l.resourceTimingReaction,
  };
  static ResourceTiming fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, ResourceTiming.any);
}

enum ResourceAllowance {
  ownAction('OwnAction'),
  allyAction('AllyAction');

  const ResourceAllowance(this.apiValue);
  final String apiValue;
  String labelOf(Dnd5eLocalizations l) => switch (this) {
    ownAction => l.resourceAllowsOwnAction,
    allyAction => l.resourceAllowsAllyAction,
  };
  static List<ResourceAllowance> listFromApi(Object? value) => [
    for (final raw in jsonStrings(value))
      for (final a in values)
        if (a.apiValue == raw) a,
  ];
}
