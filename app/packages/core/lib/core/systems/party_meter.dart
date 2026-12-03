import 'package:flutter/foundation.dart';

@immutable
class PartyMeter {
  const PartyMeter({required this.name, required this.current, required this.max});

  final String name;
  final int current;
  final int max;
}
