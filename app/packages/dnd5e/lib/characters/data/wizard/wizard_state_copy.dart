import '../../../catalog/data/models.dart'
    show AbilityScoreMethod, Background, ClassDetail, EquipmentCategoryItem, RaceDetail, Trinket;
import '../../../session/hit_point_modes.dart';
import '../../models.dart';
import 'wizard_enums.dart';
import 'wizard_state.dart';
import 'wizard_support.dart';

extension WizardStateCopy on WizardState {
  WizardState copyWith({
    int? step,
    String? name,
    Object? owner = wizardUnset,
    Object? raceIndex = wizardUnset,
    Object? subraceIndex = wizardUnset,
    bool? applyRacialBonuses,
    Object? classIndex = wizardUnset,
    Object? subclassIndex = wizardUnset,
    List<AbilityScoreMethod>? abilityMethods,
    Object? methodIndex = wizardUnset,
    Map<String, int>? pointBuyScores,
    Map<String, int>? arrayScores,
    List<String>? rollInputs,
    Map<String, int>? rollAssignment,
    Map<String, int>? manualScores,
    Object? backgroundIndex = wizardUnset,
    Set<String>? skills,
    Set<String>? languages,
    List<WizardEquipment>? equipment,
    EquipmentMode? equipmentMode,
    Map<int, Set<int>>? equipmentOptions,
    Map<String, List<EquipmentCategoryItem>>? categoryPicks,
    Object? goldRoll = wizardUnset,
    bool? keepBackgroundEquipment,
    List<CharacterSpell>? cantrips,
    List<CharacterSpell>? leveledSpells,
    Set<String>? preparedSpells,
    Object? alignment = wizardUnset,
    String? notes,
    Object? race = wizardUnset,
    Object? classDetail = wizardUnset,
    Object? background = wizardUnset,
    Object? loadError = wizardUnset,
    Object? originPlan = wizardUnset,
    Map<String, OriginAnswer>? originAnswers,
    bool? originLoading,
    Object? originError = wizardUnset,
    bool? offersStarterFeat,
    List<HitPointMode>? hitPointModes,
    HpMode? hpMode,
    Object? trinketTable = wizardUnset,
    Object? trinketRoll = wizardUnset,
    String? trinketText,
    Map<PersonalityKind, List<String>>? personality,
    String? backgroundDetail,
    String? heightText,
    String? weightText,
    Set<WizardStep>? checked,
  }) => WizardState(
    step: step ?? this.step,
    checked: checked ?? this.checked,
    name: name ?? this.name,
    owner: identical(owner, wizardUnset) ? this.owner : owner as ({String? userId})?,
    raceIndex: identical(raceIndex, wizardUnset) ? this.raceIndex : raceIndex as String?,
    subraceIndex: identical(subraceIndex, wizardUnset)
        ? this.subraceIndex
        : subraceIndex as String?,
    applyRacialBonuses: applyRacialBonuses ?? this.applyRacialBonuses,
    classIndex: identical(classIndex, wizardUnset) ? this.classIndex : classIndex as String?,
    subclassIndex: identical(subclassIndex, wizardUnset)
        ? this.subclassIndex
        : subclassIndex as String?,
    abilityMethods: abilityMethods ?? this.abilityMethods,
    methodIndex: identical(methodIndex, wizardUnset) ? this.methodIndex : methodIndex as String?,
    pointBuyScores: pointBuyScores ?? this.pointBuyScores,
    arrayScores: arrayScores ?? this.arrayScores,
    rollInputs: rollInputs ?? this.rollInputs,
    rollAssignment: rollAssignment ?? this.rollAssignment,
    manualScores: manualScores ?? this.manualScores,
    backgroundIndex: identical(backgroundIndex, wizardUnset)
        ? this.backgroundIndex
        : backgroundIndex as String?,
    skills: skills ?? this.skills,
    languages: languages ?? this.languages,
    equipment: equipment ?? this.equipment,
    equipmentMode: equipmentMode ?? this.equipmentMode,
    equipmentOptions: equipmentOptions ?? this.equipmentOptions,
    categoryPicks: categoryPicks ?? this.categoryPicks,
    goldRoll: identical(goldRoll, wizardUnset) ? this.goldRoll : goldRoll as int?,
    keepBackgroundEquipment: keepBackgroundEquipment ?? this.keepBackgroundEquipment,
    cantrips: cantrips ?? this.cantrips,
    leveledSpells: leveledSpells ?? this.leveledSpells,
    preparedSpells: preparedSpells ?? this.preparedSpells,
    alignment: identical(alignment, wizardUnset) ? this.alignment : alignment as String?,
    notes: notes ?? this.notes,
    race: identical(race, wizardUnset) ? this.race : race as RaceDetail?,
    classDetail: identical(classDetail, wizardUnset)
        ? this.classDetail
        : classDetail as ClassDetail?,
    background: identical(background, wizardUnset) ? this.background : background as Background?,
    loadError: identical(loadError, wizardUnset) ? this.loadError : loadError as String?,
    originPlan: identical(originPlan, wizardUnset) ? this.originPlan : originPlan as OriginChoices?,
    originAnswers: originAnswers ?? this.originAnswers,
    originLoading: originLoading ?? this.originLoading,
    originError: identical(originError, wizardUnset) ? this.originError : originError as String?,
    offersStarterFeat: offersStarterFeat ?? this.offersStarterFeat,
    hitPointModes: hitPointModes ?? this.hitPointModes,
    hpMode: hpMode ?? this.hpMode,
    trinketTable: identical(trinketTable, wizardUnset)
        ? this.trinketTable
        : trinketTable as List<Trinket>?,
    trinketRoll: identical(trinketRoll, wizardUnset) ? this.trinketRoll : trinketRoll as int?,
    trinketText: trinketText ?? this.trinketText,
    personality: personality ?? this.personality,
    backgroundDetail: backgroundDetail ?? this.backgroundDetail,
    heightText: heightText ?? this.heightText,
    weightText: weightText ?? this.weightText,
  );
}
