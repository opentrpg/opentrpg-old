import 'glossary.dart';

String featureLabel(String key, {String? language}) {
  final term = glossaryFeatures[key];
  if (term == null) return key;
  return isSpanishGlossary(language) ? term.es : term.original;
}

String featureName(
  String name, {
  String? contentLanguage,
  bool translated = false,
  String? language,
}) => usesGlossary(contentLanguage, translated: translated, language: language)
    ? featureTerm(name, language: language) ?? name
    : name;

String? featureOriginal(String key) => glossaryFeatures[key]?.original;

String? featureTerm(String name, {String? language}) {
  if (!isSpanishGlossary(language)) return null;
  final trimmed = name.trim();
  if (trimmed.contains(':')) return null;
  final match = RegExp(r'^(.*?)\s*(?:\((.*)\))?$').firstMatch(trimmed);
  if (match == null) return null;
  final term = glossaryFeatures[glossaryIndexOf(match[1]!)];
  if (term == null) return null;
  final suffix = match[2];
  if (suffix == null) return term.es;
  final spanish = _featureSuffix(suffix.trim());
  return spanish == null ? null : '${term.es} ($spanish)';
}

String? _featureSuffix(String suffix) {
  String count(String n, String one, String many) => n == '1' ? '1 $one' : '$n $many';
  const flight = {
    ', no flying or swim speed': ', sin velocidad de vuelo ni de nado',
    ', no flying speed': ', sin velocidad de vuelo',
  };
  final rules = <(RegExp, String Function(RegExpMatch m))>[
    (RegExp(r'^(d\d+|\d+)$'), (m) => m[1]!),
    (RegExp(r'^(\d+) uses?$'), (m) => count(m[1]!, 'uso', 'usos')),
    (RegExp(r'^(\d+) (?:die|dice)$'), (m) => count(m[1]!, 'dado', 'dados')),
    (RegExp(r'^(\d+)/rest$'), (m) => '${m[1]}/descanso'),
    (RegExp(r'^(\d+) terrain types?$'), (m) => count(m[1]!, 'tipo de terreno', 'tipos de terreno')),
    (RegExp(r'^(\d+) types?$'), (m) => count(m[1]!, 'tipo', 'tipos')),
    (RegExp(r'^(\d+) enem(?:y|ies)$'), (m) => count(m[1]!, 'enemigo', 'enemigos')),
    (RegExp(r'^(\d+)(?:st|nd|rd|th) level$'), (m) => 'nivel ${m[1]}'),
    (
      RegExp(r'^CR ([\d/]+) or below(, no flying or swim speed|, no flying speed)?$'),
      (m) => 'VD ${m[1]} o menos${flight[m[2]] ?? ''}',
    ),
  ];
  for (final (pattern, translate) in rules) {
    final m = pattern.firstMatch(suffix);
    if (m != null) return translate(m);
  }
  return null;
}
