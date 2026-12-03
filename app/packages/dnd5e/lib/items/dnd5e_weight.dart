import '../ui/measure_format.dart';

String formatWeightLb(double? weight) => weight == null ? '—' : formatPounds(weight);
