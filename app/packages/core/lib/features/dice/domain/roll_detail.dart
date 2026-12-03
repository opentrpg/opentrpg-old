import '../../../core/systems/roll_types.dart';

const _separator = ' · ';

class RollDetail {
  const RollDetail({required this.total, required this.rest, this.outcome});

  factory RollDetail.parse(String? raw, List<RollOutcome> outcomes) {
    final parts = (raw ?? '').split(_separator);
    final marker = parts.length > 1 ? parts[1] : null;
    RollOutcome? outcome;
    for (final candidate in outcomes) {
      if (candidate.key == marker) outcome = candidate;
    }
    return RollDetail(
      total: parts.first,
      rest: parts.skip(outcome == null ? 1 : 2).join(_separator),
      outcome: outcome,
    );
  }

  final String total;
  final String rest;
  final RollOutcome? outcome;

  static String build({required int total, required String breakdown, String? outcome}) =>
      ['$total', ?outcome, breakdown].join(_separator);

  String describeWithTotal() =>
      [total, describe()].where((part) => part.isNotEmpty).join(_separator);

  String describe() => [?outcome?.label, if (rest.isNotEmpty) rest].join(_separator);
}
