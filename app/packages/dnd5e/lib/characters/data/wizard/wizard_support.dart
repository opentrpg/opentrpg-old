import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/data/models.dart' show BackgroundTable;
import '../../../l10n/dnd5e_l10n.dart';
import '../../domain/character_format.dart';

const wizardPreparingClasses = {'cleric', 'druid', 'paladin', 'wizard'};

const wizardClassIndex = 'wizard';

const wizardSpellbookSize = 6;

final wizardRandomProvider = Provider<math.Random>((ref) => math.Random());

String backgroundTableDetail(BackgroundTable table, String entry) => '${table.name}: $entry';

class OriginAnswer {
  const OriginAnswer({
    this.picks = const [],
    this.feat,
    this.ability,
    this.removedSavingThrows = const [],
  });

  final List<String> picks;
  final String? feat;
  final String? ability;

  final List<String> removedSavingThrows;

  bool get isEmpty => picks.every((p) => p.trim().isEmpty) && feat == null;

  OriginAnswer copyWith({
    List<String>? picks,
    Object? feat = wizardUnset,
    Object? ability = wizardUnset,
    List<String>? removedSavingThrows,
  }) => OriginAnswer(
    picks: picks ?? this.picks,
    feat: identical(feat, wizardUnset) ? this.feat : feat as String?,
    ability: identical(ability, wizardUnset) ? this.ability : ability as String?,
    removedSavingThrows: removedSavingThrows ?? this.removedSavingThrows,
  );
}

const wizardUnset = Object();

const wizardDefaultPointBuy = <String, int>{
  'str': pointBuyMin,
  'dex': pointBuyMin,
  'con': pointBuyMin,
  'int': pointBuyMin,
  'wis': pointBuyMin,
  'cha': pointBuyMin,
};

const wizardDefaultManual = <String, int>{
  'str': 10,
  'dex': 10,
  'con': 10,
  'int': 10,
  'wis': 10,
  'cha': 10,
};

typedef WizardEquipment = ({String templateId, String name, int qty});

const trinketRollMin = 1;
const trinketRollMax = 100;

const trinketTextMaxLength = 200;

String trinketItemName(Dnd5eLocalizations l) => l.wizardControllerTrinketName;

typedef LanguageSlot = ({String key, int choose, List<String> from});

String categoryPickKey(int choice, int option, int category) => '$choice-$option-$category';

String skillIndexOf(String name) => name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), '-');

typedef WizardArgs = ({String campaignId, String? ownerUserId});
