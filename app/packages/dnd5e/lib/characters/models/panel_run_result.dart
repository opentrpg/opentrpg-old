import 'package:opentrpg_core/core/characters/models.dart';

class PanelEffectResult {
  const PanelEffectResult({
    required this.kind,
    this.value,
    this.dice,
    this.target,
    this.success,
    this.targetCharacterId,
    this.key,
    this.total,
  });

  factory PanelEffectResult.fromJson(Map<String, dynamic> json) => PanelEffectResult(
    kind: json['kind'] is String ? json['kind'] as String : '',
    value: json['value'] is num ? (json['value'] as num).toInt() : null,
    dice: json['dice'] is String ? json['dice'] as String : null,
    target: json['target'] is String ? json['target'] as String : null,
    success: json['success'] is bool ? json['success'] as bool : null,
    targetCharacterId: json['targetCharacterId'] is String
        ? json['targetCharacterId'] as String
        : null,
    key: json['key'] is String ? json['key'] as String : null,
    total: json['total'] is num ? (json['total'] as num).toInt() : null,
  );

  final String kind;
  final String? key;
  final int? total;
  final int? value;
  final String? dice;
  final String? target;
  final bool? success;
  final String? targetCharacterId;
}

class PanelRunResult {
  const PanelRunResult({required this.character, this.results = const []});

  final CharacterDetail character;
  final List<PanelEffectResult> results;
}
