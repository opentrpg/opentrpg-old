import '../../../catalog/data/models.dart'
    show AbilityScoreMethod, Background, ClassDetail, EquipmentCategoryItem, RaceDetail, Trinket;
import '../../../session/hit_point_modes.dart';
import '../../models.dart';
import 'wizard_enums.dart';
import 'wizard_support.dart';

class WizardState {
  const WizardState({
    this.step = 0,
    this.name = '',
    this.owner,
    this.raceIndex,
    this.subraceIndex,
    this.applyRacialBonuses = true,
    this.classIndex,
    this.subclassIndex,
    this.abilityMethods = const [],
    this.methodIndex,
    this.pointBuyScores = const {},
    this.arrayScores = const {},
    this.rollInputs = const ['', '', '', '', '', ''],
    this.rollAssignment = const {},
    this.manualScores = const {},
    this.backgroundIndex,
    this.skills = const {},
    this.languages = const {},
    this.equipment = const [],
    this.equipmentMode = EquipmentMode.kit,
    this.equipmentOptions = const {},
    this.categoryPicks = const {},
    this.goldRoll,
    this.keepBackgroundEquipment = false,
    this.cantrips = const [],
    this.leveledSpells = const [],
    this.preparedSpells = const {},
    this.alignment,
    this.notes = '',
    this.race,
    this.classDetail,
    this.background,
    this.loadError,
    this.originPlan,
    this.originAnswers = const {},
    this.originLoading = false,
    this.originError,
    this.offersStarterFeat = false,
    this.hitPointModes = const [],
    this.hpMode,
    this.trinketTable,
    this.trinketRoll,
    this.trinketText = '',
    this.personality = const {
      PersonalityKind.traits: ['', ''],
      PersonalityKind.ideal: [''],
      PersonalityKind.bond: [''],
      PersonalityKind.flaw: [''],
    },
    this.backgroundDetail = '',
    this.heightText = '',
    this.weightText = '',
    this.checked = const {},
  });

  final int step;

  final Set<WizardStep> checked;

  final String name;

  final ({String? userId})? owner;

  final String? raceIndex;

  final String? subraceIndex;

  final bool applyRacialBonuses;

  final String? classIndex;

  final String? subclassIndex;

  final List<AbilityScoreMethod> abilityMethods;

  final String? methodIndex;

  final Map<String, int> pointBuyScores;

  final Map<String, int> arrayScores;

  final List<String> rollInputs;

  final Map<String, int> rollAssignment;

  final Map<String, int> manualScores;

  final String? backgroundIndex;

  final Set<String> skills;

  final Set<String> languages;

  final List<WizardEquipment> equipment;

  final EquipmentMode equipmentMode;

  final Map<int, Set<int>> equipmentOptions;

  final Map<String, List<EquipmentCategoryItem>> categoryPicks;

  final int? goldRoll;

  final bool keepBackgroundEquipment;

  final List<CharacterSpell> cantrips;

  final List<CharacterSpell> leveledSpells;

  final Set<String> preparedSpells;

  final String? alignment;

  final String notes;

  final RaceDetail? race;

  final ClassDetail? classDetail;

  final Background? background;

  final String? loadError;

  final OriginChoices? originPlan;

  final Map<String, OriginAnswer> originAnswers;

  final bool originLoading;

  final String? originError;

  final bool offersStarterFeat;

  final List<HitPointMode> hitPointModes;

  final HpMode? hpMode;

  final List<Trinket>? trinketTable;

  final int? trinketRoll;

  final String trinketText;

  final Map<PersonalityKind, List<String>> personality;

  final String backgroundDetail;

  final String heightText;

  final String weightText;
}
