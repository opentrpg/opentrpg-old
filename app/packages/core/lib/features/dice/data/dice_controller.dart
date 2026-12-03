import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/alerts/session_alerts.dart';
import '../../../core/storage/local_preferences.dart';
import '../../../core/systems/game_system_ui.dart';
import '../../../core/systems/system_registry.dart';
import '../domain/dice_expression.dart';
import '../three_d/dice_throw.dart';
import 'roll_badge_json.dart';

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
    this.kind = plainRollKind,
    this.outcome,
    this.tone,
    this.system = '',
    this.badges = const [],
  });

  factory DiceHistoryEntry.fromResult(
    DiceResult result, {
    String? label,
    DateTime? at,
    String kind = plainRollKind,
    RollOutcome? outcome,
    String system = '',
    List<RollBadgeData> badges = const [],
  }) => DiceHistoryEntry(
    expression: result.expression.toString(),
    total: result.total,
    detail: result.breakdown,
    at: at ?? DateTime.now(),
    label: label,
    kind: kind,
    outcome: outcome?.key,
    tone: outcome?.tone,
    system: system,
    badges: badges,
  );

  static DiceHistoryEntry? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final expression = raw['expression'];
    final total = raw['total'];
    if (expression is! String || total is! num) return null;
    String? text(String key) =>
        raw[key] is String && (raw[key] as String).isNotEmpty ? raw[key] as String : null;
    return DiceHistoryEntry(
      expression: expression,
      total: total.toInt(),
      detail: text('detail') ?? '',
      at: DateTime.tryParse(text('at') ?? '') ?? DateTime.now(),
      label: text('label'),
      kind: text('kind') ?? plainRollKind,
      outcome: text('outcome'),
      tone: RollTone.values.where((t) => t.name == raw['tone']).firstOrNull,
      system: text('system') ?? '',
      badges: rollBadgesFromJson(raw['badges']),
    );
  }

  final String expression;
  final int total;

  final String detail;
  final DateTime at;

  final String? label;

  final String kind;

  final String? outcome;
  final RollTone? tone;

  final String system;
  final List<RollBadgeData> badges;

  Map<String, dynamic> toJson() => {
    'expression': expression,
    'total': total,
    'detail': detail,
    'at': at.toIso8601String(),
    'label': ?label,
    'kind': kind,
    'outcome': ?outcome,
    'tone': ?tone?.name,
    if (system.isNotEmpty) 'system': system,
    if (badges.isNotEmpty)
      'badges': [
        for (final b in badges) {'key': b.key, 'values': b.values},
      ],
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

  void record(DiceResult result, {String? label, String kind = plainRollKind, String? campaignId}) {
    final system = campaignId == null
        ? ref.read(defaultGameSystemUiProvider)
        : ref.read(campaignSystemUiProvider(campaignId));
    final badges = [
      for (final badge in system.rollBadges(result, RollContext(kind: kind)))
        if (badge.tone == null) badge.data,
    ];
    state = DiceState(
      history: [
        DiceHistoryEntry.fromResult(
          result,
          label: label,
          kind: kind,
          outcome: system.rollOutcome(result, RollContext(kind: kind)),
          system: system.id,
          badges: badges,
        ),
        ...state.history,
      ].take(diceHistoryLimit).toList(),
      favorites: state.favorites,
    );
    _persist();
    ref.read(diceThrowsProvider.notifier).add(result, label: label);
    unawaited(ref.read(sessionAlertsProvider).playCue(AlertCue.dice, campaignId: campaignId));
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
