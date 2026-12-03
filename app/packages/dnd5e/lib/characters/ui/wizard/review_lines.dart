import '../../../i18n/glossary.dart' show languageLabel;
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../domain/character_format.dart';
import '../../domain/class_theme.dart';
import '../../models.dart';

List<String> reviewNameLines(Dnd5eLocalizations l, WizardState state, String owner) => [
  state.name.trim(),
  if (state.alignment != null) alignmentLabel(l, state.alignment!),
  l.wizardReviewFor(owner),
];

List<String> reviewRaceLines(Dnd5eLocalizations l, WizardState state) => [
  [
    state.race?.displayName ?? state.raceIndex ?? '—',
    if (state.subrace != null) state.subrace!.displayName,
  ].join(' · '),
  if (!state.applyRacialBonuses) l.wizardReviewNoRacial,
];

List<String> reviewClassLines(Dnd5eLocalizations l, WizardState state) {
  final detail = state.classDetail;
  return [
    [
      detail?.displayName ?? classLabelOf(state.classIndex, state.classIndex ?? '—'),
      l.wizardReviewLevelOne,
      if (state.subclassIndex != null)
        detail?.subclasses.where((s) => s.index == state.subclassIndex).firstOrNull?.displayName ??
            state.subclassIndex!,
    ].join(' · '),
    if (state.hitPointModes.length > 1)
      ?state.hitPointModes.where((m) => m.mode == state.hpMode).firstOrNull?.displayName,
  ];
}

List<String> reviewAbilityLines(Dnd5eLocalizations l, WizardState state) => [
  state.abilityMethod?.displayName ?? l.wizardControllerMethodManual,
  [for (final k in abilityKeys) '${abilityAbbreviation(l, k)} ${state.finalScore(k) ?? '—'}']
      .join(' · '),
];

List<String> reviewBackgroundLines(Dnd5eLocalizations l, WizardState state) => [
  l.wizardReviewBackground(state.background?.displayName ?? l.wizardReviewBackgroundNone),
  if (state.skills.isNotEmpty || state.backgroundSkills.isNotEmpty)
    l.wizardReviewSkills(
      [...state.skills, ...state.backgroundSkills].map((s) => skillLabel(l, s)).join(', '),
    ),
  if (state.allLanguages.isNotEmpty)
    l.wizardReviewLanguages(state.allLanguages.map(languageLabel).join(', ')),
];

List<String> reviewPersonalityLines(Dnd5eLocalizations l, WizardState state) => [
  for (final kind in PersonalityKind.values)
    if (state.personalityText(kind) != null)
      '${kind.labelOf(l)}: ${state.personalityText(kind)!.replaceAll('\n', ' · ')}',
  if (state.backgroundDetail.trim().isNotEmpty) state.backgroundDetail.trim(),
  if (state.personalityWarning != null) l.wizardReviewPersonalityIncomplete,
];

List<String> reviewStarterFeatLines(Dnd5eLocalizations l, WizardState state) => [
  if (state.starterFeatChoice case final choice?)
    if (state.originAnswerOf(choice).feat case final feat?)
      choice.option(feat)?.name ?? feat
    else
      l.wizardReviewNoStarterFeat,
];

List<String> reviewEquipmentLines(Dnd5eLocalizations l, WizardState state) => [
  if (state.allEquipment.isEmpty &&
      state.startingCopper == 0 &&
      state.trinket == null &&
      state.trinketDescription == null)
    l.wizardReviewNoEquipment,
  for (final e in state.allEquipment) '${e.qty} × ${e.name}',
  if (state.trinket != null) l.wizardReviewTrinket(state.trinket!.name),
  if (state.trinketDescription != null) l.wizardReviewTrinket(state.trinketDescription!),
  if (state.startingCopper > 0) l.wizardReviewGold(copperToGoldText(state.startingCopper)),
];

List<String> reviewSpellLines(Dnd5eLocalizations l, WizardState state) => [
  if (state.spells.isEmpty) l.wizardReviewNoSpells,
  for (final s in state.spells)
    if (state.hasSpellbook && s.level != 0 && !state.preparedChosen.contains(s.spellIndex))
      l.wizardReviewInBook(s.name ?? s.spellIndex)
    else
      s.name ?? s.spellIndex,
];

List<String> reviewOriginLines(Dnd5eLocalizations l, WizardState state) => [
  for (final c in state.originChoices)
    if (!state.originAnswerOf(c).isEmpty) l.wizardReviewOriginLine(c.name, _originPicks(state, c)),
];

String _originPicks(WizardState state, OriginChoice c) {
  final answer = state.originAnswerOf(c);
  return [
    for (final p in answer.picks)
      if (p.trim().isNotEmpty) c.option(p)?.name ?? p,
    if (answer.feat != null) c.option(answer.feat!)?.name ?? answer.feat!,
  ].join(', ');
}
