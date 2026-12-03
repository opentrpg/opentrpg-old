import 'package:opentrpg_core/core/characters/models.dart';

class PanelEffectResult {
  const PanelEffectResult({
    required this.kind,
    this.value,
    this.text,
    this.success,
    this.targetCharacterId,
  });

  factory PanelEffectResult.fromJson(Map<String, dynamic> json) => PanelEffectResult(
    kind: json['kind'] is String ? json['kind'] as String : '',
    value: json['value'] is num ? (json['value'] as num).toInt() : null,
    text: json['text'] is String ? json['text'] as String : null,
    success: json['success'] is bool ? json['success'] as bool : null,
    targetCharacterId: json['targetCharacterId'] is String
        ? json['targetCharacterId'] as String
        : null,
  );

  final String kind;
  final int? value;
  final String? text;
  final bool? success;
  final String? targetCharacterId;
}

class PanelRunResult {
  const PanelRunResult({required this.character, this.results = const []});

  final CharacterDetail character;
  final List<PanelEffectResult> results;
}
