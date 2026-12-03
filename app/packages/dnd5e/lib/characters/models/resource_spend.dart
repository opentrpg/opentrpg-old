import '../../l10n/dnd5e_l10n.dart';
import 'json_support.dart';

class DicePart {
  const DicePart({required this.label, required this.text});
  factory DicePart.fromJson(Map<String, dynamic> json) =>
      DicePart(label: jsonStr(json['label']), text: jsonStr(json['text']));
  final String label;
  final String text;
}

class DiceBreakdown {
  const DiceBreakdown({required this.text, this.parts = const []});
  static DiceBreakdown? maybeFromJson(Object? value) {
    final json = jsonMap(value);
    if (json == null) return null;
    return DiceBreakdown(
      text: jsonStr(json['text']),
      parts: jsonObjects(json['parts'], DicePart.fromJson),
    );
  }

  final String text;
  final List<DicePart> parts;
  String get line => '$text = ${[for (final p in parts) '${p.text} (${p.label})'].join(' + ')}';
}

enum ResourceOnMiss {
  spend('Spend'),
  keep('Keep');

  const ResourceOnMiss(this.apiValue);
  final String apiValue;
  static ResourceOnMiss fromApi(Object? value) =>
      enumFromApi(values, (e) => e.apiValue, value, ResourceOnMiss.spend);
}

class ResourceSpend {
  const ResourceSpend({required this.max, this.onMiss = ResourceOnMiss.spend});
  static ResourceSpend? maybeFromJson(Object? value) {
    final json = jsonMap(value);
    if (json == null) return null;
    return ResourceSpend(
      max: jsonInt(json['max']) ?? 1,
      onMiss: ResourceOnMiss.fromApi(json['onMiss']),
    );
  }

  final int max;
  final ResourceOnMiss onMiss;
}

String? regainLabelOf(Dnd5eLocalizations l, String? regain) => switch (regain) {
  null || 'All' => null,
  'Half' => l.resourcesRegainHalf,
  final amount => l.resourcesRegainAmount(amount),
};
