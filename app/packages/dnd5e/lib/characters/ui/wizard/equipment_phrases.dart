import '../../../catalog/data/models.dart' hide Page;
import '../../../i18n/glossary.dart';
import '../../../i18n/spanish_phrases.dart';
import '../../../l10n/dnd5e_l10n.dart';

String equipmentItemName(StartingItem item) => item.originalName != null
    ? item.name
    : localizedTerm(GlossaryGroup.items, item.name, index: item.item, capitalize: true);

String equipmentQtyName(StartingItem item) =>
    item.quantity > 1 ? '${item.quantity} × ${equipmentItemName(item)}' : equipmentItemName(item);

String? _labelTerm(String label) =>
    glossaryTerm(GlossaryGroup.items, name: label) ??
    glossaryTerm(GlossaryGroup.equipmentCategories, name: label);

final _ifProficient = RegExp(r'\s*\(if proficient\)\s*$', caseSensitive: false);

String? composedEquipmentOption(Dnd5eLocalizations l, StartingEquipmentOption option) {
  if (option.items.isEmpty && option.categories.isEmpty) return null;
  final parts = <String>[];
  for (final pick in option.categories) {
    final singular = glossaryCategorySingulars[pick.category];
    if (singular == null) return null;
    final plural = glossaryTerm(GlossaryGroup.equipmentCategories, index: pick.category);
    parts.add(spanishCount(pick.choose, singular, plural: plural));
  }
  for (final item in option.items) {
    final term = glossaryTerm(GlossaryGroup.items, index: item.item, name: item.name);
    if (term == null) return null;
    parts.add(spanishCount(item.quantity, term));
  }
  final text = spanishList(parts);
  return _ifProficient.hasMatch(option.label) ? l.wizardEquipmentIfProficient(text) : text;
}

String equipmentOptionTitle(Dnd5eLocalizations l, StartingEquipmentOption option) {
  final term = _labelTerm(option.label) ?? composedEquipmentOption(l, option);
  return term == null ? option.label : capitalizeFirst(term);
}

bool equipmentOptionIsComposed(Dnd5eLocalizations l, StartingEquipmentOption option) =>
    _labelTerm(option.label) == null && composedEquipmentOption(l, option) != null;

List<String?> _choiceTerms(Dnd5eLocalizations l, StartingEquipmentChoice choice) => [
  for (final o in choice.options) composedEquipmentOption(l, o) ?? _labelTerm(o.label),
];

bool equipmentChoiceShowsDescription(Dnd5eLocalizations l, StartingEquipmentChoice choice) {
  final terms = _choiceTerms(l, choice);
  return terms.isEmpty || terms.contains(null);
}

String equipmentChoiceHeading(Dnd5eLocalizations l, StartingEquipmentChoice choice) {
  final terms = _choiceTerms(l, choice);
  if (terms.isEmpty || terms.contains(null)) return choice.description;
  if (terms.length == 1) return capitalizeFirst(terms.single!);
  final parts = [
    for (var i = 0; i < terms.length; i++) '(${String.fromCharCode(0x61 + i)}) ${terms[i]}',
  ];
  return l.wizardEquipmentOr(parts.sublist(0, parts.length - 1).join(', '), parts.last);
}

String equipmentCategoryName(StartingCategoryPick pick) =>
    localizedTerm(GlossaryGroup.equipmentCategories, pick.name, index: pick.category);
