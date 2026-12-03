import 'json_support.dart';

enum ChoiceLinkRule {
  same('same'),
  within('within');

  const ChoiceLinkRule(this.apiValue);
  final String apiValue;
  static ChoiceLinkRule fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, ChoiceLinkRule.within);
}

class ChoiceLink {
  const ChoiceLink({required this.choiceKey, required this.rule});
  final String choiceKey;
  final ChoiceLinkRule rule;
  bool get isSame => rule == ChoiceLinkRule.same;
  bool get isWithin => rule == ChoiceLinkRule.within;
  static ChoiceLink? fromJson(Object? json) => switch (jsonMap(json)) {
    final m? => ChoiceLink(
      choiceKey: jsonStr(m['choiceKey']),
      rule: ChoiceLinkRule.fromApi(m['rule']),
    ),
    null => null,
  };
}
