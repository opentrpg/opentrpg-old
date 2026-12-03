import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/storage/local_preferences.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../domain/dice_expression.dart';
import '../domain/roll_markers.dart';
import '../three_d/dice_throw.dart';

const diceHistoryLimit = 100;

const _historyKey = 'dice.history';
const _favoritesKey = 'dice.favorites';

class DiceHistoryEntry {
  const DiceHistoryEntry({
    required this.expression,
    required this.total,
    required this.detail,
    required this.at,
    this.label,
    this.critical = false,
    this.fumble = false,
    this.kind = RollKind.check,
    this.natural,
  });

  factory DiceHistoryEntry.fromResult(
    DiceResult result, {
    String? label,
    DateTime? at,
    RollKind kind = RollKind.check,
    RollClass rollClass = RollClass.normal,
  }) => DiceHistoryEntry(
    expression: result.expression.toString(),
    total: result.total,
    detail: result.breakdown,
    at: at ?? DateTime.now(),
    label: label,
    critical: rollClass == RollClass.critical,
    fumble: rollClass == RollClass.fumble,
    kind: kind,
    natural: result.d20Value,
  );

  static DiceHistoryEntry? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final expression = raw['expression'];
    final total = raw['total'];
    if (expression is! String || total is! num) return null;
    final label = raw['label'];
    return DiceHistoryEntry(
      expression: expression,
      total: total.toInt(),
      detail: raw['detail'] is String ? raw['detail'] as String : '',
      at: DateTime.tryParse(raw['at'] is String ? raw['at'] as String : '') ?? DateTime.now(),
      label: label is String && label.isNotEmpty ? label : null,
      critical: raw['critical'] == true,
      fumble: raw['fumble'] == true,
      kind: RollKind.fromStorage(raw['kind']) ?? _legacyKind(label),
      natural: raw['natural'] is num ? (raw['natural'] as num).toInt() : null,
    );
  }

  static RollKind _legacyKind(Object? label) {
    if (label is! String) return RollKind.check;
    if (label.startsWith(legacyAttackLabelPrefix)) return RollKind.attack;
    if (label.startsWith(legacyDeathSaveLabelPrefix)) return RollKind.deathSave;
    return RollKind.check;
  }

  final String expression;
  final int total;

  final String detail;
  final DateTime at;

  final String? label;

  final bool critical;
  final bool fumble;

  final RollKind kind;

  final int? natural;

  bool get showsCritical => critical && kind.hasNaturalEffects;

  bool get showsFumble => fumble && kind.hasNaturalEffects;

  Map<String, dynamic> toJson() => {
    'expression': expression,
    'total': total,
    'detail': detail,
    'at': at.toIso8601String(),
    'label': ?label,
    if (critical) 'critical': true,
    if (fumble) 'fumble': true,
    'kind': kind.name,
    'natural': ?natural,
  };
}

class DiceState {
  const DiceState({this.history = const [], this.favorites = const []});

  final List<DiceHistoryEntry> history;

  final List<String> favorites;
}

final diceRandomProvider = Provider<Random>((ref) => Random());

class DiceController extends Notifier<DiceState> {
  SharedPreferences? get _prefs => ref.read(localPreferencesProvider);

  @override
  DiceState build() {
    final prefs = _prefs;
    if (prefs == null) return const DiceState();
    final history = <DiceHistoryEntry>[];
    for (final line in prefs.getStringList(_historyKey) ?? const <String>[]) {
      try {
        final entry = DiceHistoryEntry.tryFromJson(jsonDecode(line));
        if (entry != null) history.add(entry);
      } on FormatException {
        continue;
      }
    }
    return DiceState(
      history: history.take(diceHistoryLimit).toList(),
      favorites: prefs.getStringList(_favoritesKey) ?? const <String>[],
    );
  }

  void _persist() {
    final prefs = _prefs;
    if (prefs == null) return;
    prefs.setStringList(_historyKey, [
      for (final e in state.history) jsonEncode(e.toJson()),
    ]).ignore();
    prefs.setStringList(_favoritesKey, state.favorites).ignore();
  }

  void record(DiceResult result, {String? label, RollKind kind = RollKind.check}) {
    state = DiceState(
      history: [
        DiceHistoryEntry.fromResult(
          result,
          label: label,
          kind: kind,
          rollClass: ref.read(defaultGameSystemUiProvider).classifyRoll(result),
        ),
        ...state.history,
      ].take(diceHistoryLimit).toList(),
      favorites: state.favorites,
    );
    _persist();
    ref.read(diceThrowsProvider.notifier).add(result, label: label);
  }

  void clearHistory() {
    state = DiceState(favorites: state.favorites);
    _persist();
  }

  void toggleFavorite(String expression) {
    final favorites = [...state.favorites];
    if (!favorites.remove(expression)) favorites.add(expression);
    state = DiceState(history: state.history, favorites: favorites);
    _persist();
  }
}

final diceControllerProvider = NotifierProvider<DiceController, DiceState>(DiceController.new);
