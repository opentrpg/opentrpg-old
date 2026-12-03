import '../../../session/hit_point_modes.dart';
import '../../models.dart';
import 'level_up_selection.dart';

class LevelUpState {
  const LevelUpState({
    this.classIndex,
    this.plan,
    this.loading = true,
    this.loadError,
    this.character,
    this.step = 0,
    this.hitPointsText = '',
    this.hitPointModes = const [],
    this.hpMode,
    this.selections = const {},
    this.submitting = false,
    this.submitError,
    this.completed,
  });

  final String? classIndex;

  final LevelUpPlan? plan;

  final bool loading;

  final String? loadError;

  final CharacterDetail? character;

  final int step;

  final String hitPointsText;

  final List<HitPointMode> hitPointModes;

  final HpMode? hpMode;

  final Map<String, LevelUpSelection> selections;

  final bool submitting;

  final String? submitError;

  final CharacterDetail? completed;

  LevelUpState copyWith({
    Object? classIndex = levelUpUnset,
    Object? plan = levelUpUnset,
    bool? loading,
    Object? loadError = levelUpUnset,
    Object? character = levelUpUnset,
    int? step,
    String? hitPointsText,
    List<HitPointMode>? hitPointModes,
    Object? hpMode = levelUpUnset,
    Map<String, LevelUpSelection>? selections,
    bool? submitting,
    Object? submitError = levelUpUnset,
    Object? completed = levelUpUnset,
  }) => LevelUpState(
    classIndex: classIndex == levelUpUnset ? this.classIndex : classIndex as String?,
    plan: plan == levelUpUnset ? this.plan : plan as LevelUpPlan?,
    loading: loading ?? this.loading,
    loadError: loadError == levelUpUnset ? this.loadError : loadError as String?,
    character: character == levelUpUnset ? this.character : character as CharacterDetail?,
    step: step ?? this.step,
    hitPointsText: hitPointsText ?? this.hitPointsText,
    hitPointModes: hitPointModes ?? this.hitPointModes,
    hpMode: hpMode == levelUpUnset ? this.hpMode : hpMode as HpMode?,
    selections: selections ?? this.selections,
    submitting: submitting ?? this.submitting,
    submitError: submitError == levelUpUnset ? this.submitError : submitError as String?,
    completed: completed == levelUpUnset ? this.completed : completed as CharacterDetail?,
  );

  LevelUpSelection selectionOf(String key) => selections[key] ?? const LevelUpSelection();

  String? get selectedClassIndex => classIndex ?? plan?.classIndex;

  bool get planIsCurrent => plan != null && !loading && plan!.classIndex == selectedClassIndex;
}
