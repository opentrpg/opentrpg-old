import 'character_strings.dart';
import 'models.dart';

typedef PayloadLine = ({String label, String value});

typedef FieldChange = ({String label, String? before, String after});

abstract class ChangeDetail {
  const ChangeDetail();
}

final class SheetChangeDetail extends ChangeDetail {
  const SheetChangeDetail(this.fields);

  final List<FieldChange> fields;
}

final class ItemChangeDetail extends ChangeDetail {
  const ItemChangeDetail({
    required this.name,
    required this.quantity,
    required this.custom,
    required this.lines,
    required this.modifiers,
  });

  final String name;
  final int quantity;

  final bool custom;

  final List<PayloadLine> lines;

  final List<String> modifiers;
}

final class RemoveItemDetail extends ChangeDetail {
  const RemoveItemDetail({required this.name, required this.quantity, this.had});

  final String name;
  final int quantity;
  final int? had;

  int? get left => had == null ? null : had! - quantity;
}

final class MoneyChangeDetail extends ChangeDetail {
  const MoneyChangeDetail({required this.deltaCp, this.beforeCp, this.reason});

  final int deltaCp;
  final int? beforeCp;
  final String? reason;

  int? get afterCp => beforeCp == null ? null : beforeCp! + deltaCp;
}

final class PlainChangeDetail extends ChangeDetail {
  const PlainChangeDetail(this.lines);

  final List<PayloadLine> lines;
}

int? _int(Object? value) => value is num ? value.toInt() : int.tryParse('$value');

ChangeDetail? describeCoreChange(ChangeRequest request) {
  final payload = request.payload;
  final before = request.before;
  return switch (request.type) {
    ChangeRequestType.removeItem => RemoveItemDetail(
      name: '${payload['itemName'] ?? 'Objeto'}',
      quantity: _int(payload['quantity']) ?? 1,
      had: _int(before?['quantity']),
    ),
    ChangeRequestType.adjustMoney => MoneyChangeDetail(
      deltaCp: _int(payload['deltaCp']) ?? 0,
      beforeCp: _int(before?['copperPieces']),
      reason: payload['reason'] is String && '${payload['reason']}'.isNotEmpty
          ? '${payload['reason']}'
          : null,
    ),
    _ => null,
  };
}

String changeSummary(
  ChangeDetail detail, {
  required ChangeRequestType type,
  required String Function(int copper) formatMoney,
}) {
  final s = characterStrings();
  String count(int quantity) => quantity > 1 ? ' ×$quantity' : '';
  final changed = detail is SheetChangeDetail
      ? [
          for (final f in detail.fields)
            if (f.before != f.after) f,
        ]
      : const <FieldChange>[];
  return switch (detail) {
    SheetChangeDetail() when changed.isNotEmpty => [
      changed.first.before == null
          ? '${changed.first.label}: ${changed.first.after}'
          : '${changed.first.label} ${changed.first.before} → ${changed.first.after}',
      if (changed.length > 1) s.changeSummaryMore(changed.length - 1),
    ].join(' · '),
    ItemChangeDetail(:final name, :final quantity) => s.changeSummaryAddItem(name, count(quantity)),
    RemoveItemDetail(:final name, :final quantity) => s.changeSummaryRemoveItem(
      name,
      count(quantity),
    ),
    MoneyChangeDetail(:final deltaCp) =>
      deltaCp >= 0
          ? s.changeSummaryReceive(formatMoney(deltaCp))
          : s.changeSummaryGive(formatMoney(-deltaCp)),
    PlainChangeDetail(:final lines) when lines.isNotEmpty =>
      '${lines.first.label}: ${lines.first.value}',
    _ => type == ChangeRequestType.activate ? s.changeSummaryActivate : type.label,
  };
}

List<PayloadLine> genericPayloadLines(Map<String, dynamic> payload) => [
  for (final e in payload.entries) (label: e.key, value: e.value == null ? '—' : '${e.value}'),
];
