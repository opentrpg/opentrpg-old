import 'dart:convert';

import 'package:opentrpg_dnd5e/characters/models.dart';

import 'fakes.dart';
import 'character_fakes_base.dart';

mixin FakeSpellPreparationOps on FakeCharactersBase {
  final Map<String, Map<String, dynamic>> preparations = {};

  final List<Map<String, List<String>>> prepareBodies = [];
  int keepCalls = 0;

  Object? prepareError;

  @override
  Future<SpellPreparation> spellPreparation(String id) async {
    failIfConfigured();
    final json = preparations[id];
    if (json == null) throw dioError(409);
    return SpellPreparation.fromJson(jsonDecode(jsonEncode(json)) as Map<String, dynamic>);
  }

  @override
  Future<CharacterDetail> prepareSpells(String id, Map<String, List<String>> classes) async {
    failIfConfigured();
    prepareBodies.add({
      for (final e in classes.entries) e.key: [...e.value],
    });
    if (prepareError != null) throw prepareError!;
    _completePreparation(id);
    return get(id);
  }

  @override
  Future<CharacterDetail> keepSpellPreparation(String id) async {
    failIfConfigured();
    keepCalls++;
    if (prepareError != null) throw prepareError!;
    _completePreparation(id);
    return get(id);
  }

  void _completePreparation(String id) {
    final json = characterJson(id);
    json['spellPreparationPending'] = false;
    json['spellPreparationReason'] = null;
    preparations[id]?['pending'] = false;
  }

  void setSpellPreparationPending(String id, {String reason = 'LongRest'}) {
    final json = characterJson(id);
    json['spellPreparationPending'] = true;
    json['spellPreparationReason'] = reason;
  }
}
