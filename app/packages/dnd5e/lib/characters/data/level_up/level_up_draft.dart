import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';

import '../../models.dart';
import 'level_up_selection.dart';

class LevelUpDraft {
  const LevelUpDraft({
    required this.targetLevel,
    this.classIndex,
    this.stepId = '',
    this.stepNumber = 1,
    this.stepCount = 0,
    this.hitPointsText = '',
    this.hpMode,
    this.selections = const {},
  });

  factory LevelUpDraft.fromJson(Map<String, dynamic> json) => LevelUpDraft(
    targetLevel: json['targetLevel'] as int,
    classIndex: json['classIndex'] as String?,
    stepId: json['stepId'] as String? ?? '',
    stepNumber: json['stepNumber'] as int? ?? 1,
    stepCount: json['stepCount'] as int? ?? 0,
    hitPointsText: json['hitPointsText'] as String? ?? '',
    hpMode: HpMode.values.where((m) => m.apiValue == json['hpMode']).firstOrNull,
    selections: {
      for (final e in (json['selections'] as Map? ?? const {}).entries)
        e.key as String: _selectionFromJson(e.value as Map),
    },
  );

  final int targetLevel;
  final String? classIndex;
  final String stepId;
  final int stepNumber;
  final int stepCount;
  final String hitPointsText;
  final HpMode? hpMode;
  final Map<String, LevelUpSelection> selections;

  Map<String, Object?> toJson() => {
    'targetLevel': targetLevel,
    'classIndex': classIndex,
    'stepId': stepId,
    'stepNumber': stepNumber,
    'stepCount': stepCount,
    'hitPointsText': hitPointsText,
    'hpMode': hpMode?.apiValue,
    'selections': {for (final e in selections.entries) e.key: _selectionToJson(e.value)},
  };
}

Map<String, Object?> _selectionToJson(LevelUpSelection s) => {
  'selected': s.selected,
  'replaced': s.replaced,
  'mode': s.mode.name,
  'asi': s.asi,
  'feat': s.feat,
  'featAbility': s.featAbility,
  'removedSavingThrows': s.removedSavingThrows,
};

List<String> _strings(Object? value) => [for (final v in value as List? ?? const []) '$v'];

LevelUpSelection _selectionFromJson(Map json) => LevelUpSelection(
  selected: _strings(json['selected']),
  replaced: _strings(json['replaced']),
  mode:
      ImprovementMode.values.where((m) => m.name == json['mode']).firstOrNull ??
      ImprovementMode.asi,
  asi: {
    for (final e in (json['asi'] as Map? ?? const {}).entries) '${e.key}': (e.value as num).toInt(),
  },
  feat: json['feat'] as String?,
  featAbility: json['featAbility'] as String?,
  removedSavingThrows: _strings(json['removedSavingThrows']),
);

String levelUpDraftKey(String characterId) => 'levelUpDraft:$characterId';

class LevelUpDraftStore extends Notifier<LevelUpDraft?> {
  LevelUpDraftStore(this.characterId);

  final String characterId;

  @override
  LevelUpDraft? build() {
    final raw = ref.read(localPreferencesProvider)?.getString(levelUpDraftKey(characterId));
    if (raw == null) return null;
    try {
      return LevelUpDraft.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return null;
    }
  }

  void save(LevelUpDraft draft) {
    state = draft;
    ref
        .read(localPreferencesProvider)
        ?.setString(levelUpDraftKey(characterId), jsonEncode(draft.toJson()))
        .ignore();
  }

  void clear() {
    if (state == null) return;
    state = null;
    ref.read(localPreferencesProvider)?.remove(levelUpDraftKey(characterId)).ignore();
  }
}

final levelUpDraftProvider = NotifierProvider.family<LevelUpDraftStore, LevelUpDraft?, String>(
  LevelUpDraftStore.new,
);
