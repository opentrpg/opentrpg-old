import 'package:opentrpg_core/core/characters/character_enums.dart';

abstract final class Dnd5eChangeRequestType {
  static const companion = ChangeRequestType('Companion');
  static const itemEnhancement = ChangeRequestType('ItemEnhancement');
  static const retrainChoice = ChangeRequestType('RetrainChoice');
}
