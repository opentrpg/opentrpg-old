import 'package:flutter/foundation.dart' show immutable;

@immutable
class RollContext {
  const RollContext({this.kind, this.system = const {}});

  final String? kind;
  final Map<String, Object?> system;
}
