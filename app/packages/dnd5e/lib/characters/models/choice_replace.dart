import 'json_support.dart';

class ChoiceReplace {
  const ChoiceReplace({required this.policy, this.levels = const [], this.rest, this.count = 1});

  factory ChoiceReplace.fromJson(Map<String, dynamic> json) => ChoiceReplace(
    policy: jsonStr(json['policy']),
    levels: [for (final l in (json['levels'] as List? ?? const [])) ?jsonInt(l)],
    rest: jsonStrOrNull(json['rest']),
    count: jsonInt(json['count']) ?? 1,
  );

  static const everyLevel = 'everyLevel';
  static const whenGainingNew = 'whenGainingNew';
  static const atLevels = 'atLevels';
  static const onRest = 'onRest';

  final String policy;

  final List<int> levels;

  final String? rest;

  final int count;
}
