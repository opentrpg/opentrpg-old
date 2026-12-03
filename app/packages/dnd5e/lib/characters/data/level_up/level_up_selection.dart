const improvementMaxScore = 20;

const improvementPoints = 2;

enum LevelUpStepKind { classChoice, hitPoints, choice, review }

class LevelUpStep {
  const LevelUpStep._(this.kind, [this.choiceKey]);

  const LevelUpStep.choice(String key) : this._(LevelUpStepKind.choice, key);

  static const classChoice = LevelUpStep._(LevelUpStepKind.classChoice);
  static const hitPoints = LevelUpStep._(LevelUpStepKind.hitPoints);
  static const review = LevelUpStep._(LevelUpStepKind.review);

  final LevelUpStepKind kind;
  final String? choiceKey;

  String get id => switch (kind) {
    LevelUpStepKind.classChoice => 'class',
    LevelUpStepKind.hitPoints => 'hp',
    LevelUpStepKind.choice => 'choice-$choiceKey',
    LevelUpStepKind.review => 'review',
  };

  @override
  bool operator ==(Object other) =>
      other is LevelUpStep && other.kind == kind && other.choiceKey == choiceKey;

  @override
  int get hashCode => Object.hash(kind, choiceKey);
}

enum ImprovementMode { asi, feat }

class LevelUpSelection {
  const LevelUpSelection({
    this.selected = const [],
    this.replaced,
    this.mode = ImprovementMode.asi,
    this.asi = const {},
    this.feat,
    this.featAbility,
    this.removedSavingThrows = const [],
  });

  final List<String> selected;

  final String? replaced;
  final ImprovementMode mode;

  final Map<String, int> asi;
  final String? feat;

  final String? featAbility;

  final List<String> removedSavingThrows;

  int get asiTotal => asi.values.fold(0, (sum, v) => sum + v);

  bool get isEmpty =>
      selected.every((s) => s.trim().isEmpty) && replaced == null && asiTotal == 0 && feat == null;

  LevelUpSelection copyWith({
    List<String>? selected,
    Object? replaced = levelUpUnset,
    ImprovementMode? mode,
    Map<String, int>? asi,
    Object? feat = levelUpUnset,
    Object? featAbility = levelUpUnset,
    List<String>? removedSavingThrows,
  }) => LevelUpSelection(
    removedSavingThrows: removedSavingThrows ?? this.removedSavingThrows,
    selected: selected ?? this.selected,
    replaced: replaced == levelUpUnset ? this.replaced : replaced as String?,
    mode: mode ?? this.mode,
    asi: asi ?? this.asi,
    feat: feat == levelUpUnset ? this.feat : feat as String?,
    featAbility: featAbility == levelUpUnset ? this.featAbility : featAbility as String?,
  );
}

const levelUpUnset = Object();
