import '../../../l10n/core_l10n.dart';

const _separator = ' · ';
const _criticalToken = 'critical';
const _fumbleToken = 'fumble';

class RollDetail {
  const RollDetail({
    required this.total,
    required this.rest,
    this.critical = false,
    this.fumble = false,
  });

  factory RollDetail.parse(String? raw) {
    final parts = (raw ?? '').split(_separator);
    final marker = parts.length > 1 ? parts[1] : null;
    final critical = marker == _criticalToken;
    final fumble = marker == _fumbleToken;
    return RollDetail(
      total: parts.first,
      rest: parts.skip(critical || fumble ? 2 : 1).join(_separator),
      critical: critical,
      fumble: fumble,
    );
  }

  final String total;
  final String rest;
  final bool critical;
  final bool fumble;

  static String build({
    required int total,
    required String breakdown,
    bool critical = false,
    bool fumble = false,
  }) => [
    '$total',
    if (critical) _criticalToken else if (fumble) _fumbleToken,
    breakdown,
  ].join(_separator);

  String describeWithTotal(CoreLocalizations l) =>
      [total, describe(l)].where((part) => part.isNotEmpty).join(_separator);

  String describe(CoreLocalizations l) => [
    if (critical) l.rollCritical else if (fumble) l.rollFumble,
    if (rest.isNotEmpty) rest,
  ].join(_separator);
}
