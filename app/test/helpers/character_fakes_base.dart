import 'dart:convert';

import 'package:opentrpg_core/features/characters/data/characters_repository.dart';
import 'package:opentrpg_dnd5e/characters/dnd5e_characters_repository.dart';
import 'package:opentrpg_dnd5e/characters/models.dart';

import 'fakes.dart';

abstract class FakeCharactersBase implements CharactersRepository, Dnd5eCharactersRepository {
  FakeCharactersBase({
    List<Map<String, dynamic>> characters = const [],
    List<ChangeRequest> requests = const [],
    this.currentUserId = 'u1',
    this.isDm = false,
  }) : characterJsons = {for (final c in characters) c['id'] as String: Map.of(c)},
       requests = [...requests];

  final Map<String, Map<String, dynamic>> characterJsons;
  final List<ChangeRequest> requests;
  final String currentUserId;
  final bool isDm;
  Object? error;

  final List<({String name, ({String? userId})? owner})> created = [];
  final List<SheetPatch> patches = [];
  final List<String> activated = [];
  final List<String> submitted = [];
  final List<String> deleted = [];
  final List<String?> portraits = [];

  void failIfConfigured() {
    if (error != null) throw error!;
  }

  Map<String, dynamic> characterJson(String id) => characterJsons[id] ?? (throw dioError(404));

  void changeCombat(String id, void Function(Map<String, dynamic> combat) change) {
    final json = characterJson(id);
    final combat = jsonDecode(jsonEncode(json['combat'] ?? <String, dynamic>{}));
    change(combat as Map<String, dynamic>);
    json['combat'] = combat;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
