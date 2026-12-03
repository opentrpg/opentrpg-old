import 'package:opentrpg_core/core/characters/character_enums.dart';

import '../../l10n/dnd5e_l10n.dart';

abstract final class Dnd5eChangeRequestType {
  static const companion = ChangeRequestType('Companion');
  static const itemEnhancement = ChangeRequestType('ItemEnhancement');
  static const retrainChoice = ChangeRequestType('RetrainChoice');
}

String? dnd5eChangeRequestTypeLabel(Dnd5eLocalizations l, String apiValue) => switch (apiValue) {
  'Companion' => l.changeRequestTypeCompanion,
  'ItemEnhancement' => l.changeRequestTypeItemEnhancement,
  'RetrainChoice' => l.changeRequestTypeRetrainChoice,
  _ => null,
};
