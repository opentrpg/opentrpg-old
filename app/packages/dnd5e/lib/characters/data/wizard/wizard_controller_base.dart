import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';

import '../../../catalog/data/catalog_repository.dart';
import '../../dnd5e_characters_repository.dart';
import 'wizard_state.dart';
import 'wizard_support.dart';

mixin WizardControllerBase on Notifier<WizardState> {
  WizardArgs get args;

  String get campaignId => args.campaignId;

  String? createdId;
  bool sheetSaved = false;
  bool originSaved = false;
  int itemsAdded = 0;
  bool trinketAdded = false;
  int originRequest = 0;

  CatalogRepository get catalog => ref.read(catalogRepositoryProvider);

  CharactersRepository get characters => ref.read(charactersRepositoryProvider);

  Dnd5eCharactersRepository get dnd5e => ref.read(dnd5eCharactersRepositoryProvider);

  Future<void> loadOrigin();

  Future<void> loadTrinkets();

  Future<void> saveOrigin();

  Future<String> ensureDraft();

  void pruneAnswers();

  Future<({String? userId})?> ownerToSend(WizardState s);
}
