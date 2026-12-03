import 'package:opentrpg_core/core/catalog/content_original.dart';

import 'glossary.dart';
import 'glossary_es/monsters_a.dart';
import 'glossary_es/monsters_b.dart';

const glossaryMonsters = {...glossaryMonstersA, ...glossaryMonstersB};

String monsterIndexOf(String name) =>
    glossaryIndexOf(name.replaceAll('/', ' ')).replaceAll(RegExp(r'-form$'), '');

String? monsterTerm({String? index, String? name, String? language}) {
  if (!isSpanishGlossary(language)) return null;
  if (index != null && index.isNotEmpty) {
    final term = glossaryMonsters[index];
    if (term != null) return term;
  }
  if (name == null || name.isEmpty) return null;
  return glossaryMonsters[monsterIndexOf(name)];
}

String monsterName(
  String name, {
  String? index,
  String? contentLanguage,
  ContentOriginal? original,
  String? language,
}) => usesGlossary(contentLanguage, translated: original != null, language: language)
    ? monsterTerm(index: index, name: name, language: language) ?? name
    : name;
