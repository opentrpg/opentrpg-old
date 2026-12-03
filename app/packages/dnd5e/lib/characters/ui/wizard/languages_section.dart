import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/ui/selection_grid.dart';

import '../../../catalog/data/catalog_controllers.dart';
import '../../../catalog/data/models.dart' show ReferenceEntry, ReferenceKinds;
import '../../../catalog/ui/condition_sheet.dart' show showInfoSheet;
import '../../../i18n/glossary.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import 'class_skills_section.dart' show proficiencyCounterStyle;

final srdLanguages = <String, String>{
  for (final name in const [
    'Common',
    'Dwarvish',
    'Elvish',
    'Giant',
    'Gnomish',
    'Goblin',
    'Halfling',
    'Orc',
    'Abyssal',
    'Celestial',
    'Draconic',
    'Deep Speech',
    'Infernal',
    'Primordial',
    'Sylvan',
    'Undercommon',
  ])
    name: languageLabel(name),
};

const _standardLanguages = {
  'Common',
  'Dwarvish',
  'Elvish',
  'Giant',
  'Gnomish',
  'Goblin',
  'Halfling',
  'Orc',
};

class LanguagesSection extends ConsumerWidget {
  const LanguagesSection({super.key, required this.args});

  final WizardArgs args;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final languageCatalog = _languagesByName(
      ref.watch(referenceProvider(ReferenceKinds.languages)).value,
    );
    final theme = Theme.of(context);
    final fixed = state.fixedLanguages;
    final toChoose = state.languagesToChoose;
    final remaining = state.languagesRemaining;
    final showErrors = state.showsErrorsOf(WizardStep.background);
    final invalid =
        showErrors &&
        (state.languages.length > toChoose ||
            state.distributeLanguages(state.languages.toList()) == null);
    final languages = <String>{
      ...srdLanguages.keys,
      ...fixed,
      ...state.languages,
      for (final slot in state.languageSlots) ...slot.from,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(l.wizardLanguagesTitle, padding: const EdgeInsets.only(top: 20, bottom: 4)),
        Text(
          toChoose == 0
              ? l.wizardLanguagesNone
              : l.wizardLanguagesCounter(state.languages.length, toChoose),
          key: const Key('wizard-languages-counter'),
          style: proficiencyCounterStyle(context, invalid),
        ),
        if (toChoose > 0 && remaining > 0)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(
              l.wizardLanguagesRemaining(remaining),
              key: const Key('wizard-languages-remaining'),
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.tertiary),
            ),
          ),
        for (final group in [
          (l.wizardLanguagesStandard, languages.where(_standardLanguages.contains).toList()),
          (
            l.wizardLanguagesExotic,
            languages.where((code) => !_standardLanguages.contains(code)).toList(),
          ),
        ])
          if (group.$2.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.only(top: 12, bottom: 6),
              child: Text(group.$1, style: theme.textTheme.labelLarge),
            ),
            SelectionGrid(
              onToggle: controller.toggleLanguage,
              items: [
                for (final language in group.$2)
                  SelectionItem(
                    id: language,
                    tileKey: Key('lang-$language'),
                    infoKey: Key('lang-info-$language'),
                    onInfo: languageCatalog[language.toLowerCase()] == null
                        ? null
                        : () => _showLanguage(
                            context,
                            language,
                            languageCatalog[language.toLowerCase()]!,
                          ),
                    label: languageLabel(language),
                    caption: fixed.contains(language) ? l.wizardLanguageFromRace : null,
                    state: fixed.contains(language)
                        ? SelectionState.locked
                        : state.languages.contains(language)
                        ? SelectionState.selected
                        : state.canPickLanguage(language)
                        ? SelectionState.available
                        : SelectionState.blocked,
                  ),
              ],
            ),
          ],
      ],
    );
  }
}

Map<String, ReferenceEntry> _languagesByName(Map<String, ReferenceEntry>? entries) => {
  for (final e in entries?.values ?? const <ReferenceEntry>[]) ...{
    e.index.toLowerCase(): e,
    e.name.toLowerCase(): e,
  },
};

void _showLanguage(BuildContext context, String language, ReferenceEntry entry) {
  showInfoSheet(
    context,
    key: Key('lang-sheet-$language'),
    title: languageLabel(language),
    description: entry.description,
  );
}
