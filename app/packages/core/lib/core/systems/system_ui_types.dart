import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../features/items/data/models.dart';
import '../characters/models.dart';
import '../theme/icons.dart';

@immutable
class SheetTab {
  const SheetTab({required this.id, required this.label, required this.builder});

  final String id;

  final String label;
  final WidgetBuilder builder;

  Key get tabKey => Key('tab-$id');
}

@immutable
class CompendiumTab {
  const CompendiumTab({required this.id, required this.label, required this.builder});

  final String id;
  final String label;
  final WidgetBuilder builder;

  Key get tabKey => Key('tab-$id');
}

@immutable
class SystemAttribution {
  const SystemAttribution({
    required this.id,
    required this.ruleset,
    required this.text,
    required this.licenseId,
    required this.licenseTitle,
    required this.licenseAsset,
    this.serverText,
  });

  final String id;

  final String ruleset;

  final String text;

  final ProviderListenable<AsyncValue<String>>? serverText;

  final String licenseId;

  final String licenseTitle;

  final String licenseAsset;
}

@immutable
class SheetEditorScope {
  const SheetEditorScope({required this.character});

  final CharacterDetail character;
}

@immutable
class HeightWeightScope {
  const HeightWeightScope({
    required this.title,
    required this.keyPrefix,
    required this.onRolled,
    this.raceIndex,
    this.subraceIndex,
  });

  final Widget title;

  final String keyPrefix;
  final String? raceIndex;
  final String? subraceIndex;

  final void Function(int heightInches, int weightPounds) onRolled;
}

@immutable
class ItemFormScope {
  const ItemFormScope({required this.formKey, this.template, this.templateMode = false});

  final GlobalKey formKey;

  final ItemSummary? template;
  final bool templateMode;
}

abstract interface class ItemFormReader {
  bool validate();

  Map<String, dynamic> readTemplate();

  ItemOverrides readOverrides({ItemSummary? template});
}

@immutable
class InventoryLimits {
  const InventoryLimits({this.carryCapacity, this.boundCount = 0});

  final double? carryCapacity;
  final int boundCount;
}

typedef ItemFact = ({String label, String? value, List<String> fields});

typedef ItemModifiersView = ({Widget? view, List<String> fields});

typedef TableCharacter = ({String id, String name});

@immutable
class CampaignEventNotice {
  const CampaignEventNotice({
    required this.id,
    required this.text,
    this.icon,
    this.openSession = false,
  });

  final String id;
  final String text;
  final AppIcons? icon;
  final bool openSession;
}

typedef PartyColumnsBuilder = Widget Function(Widget roster, Widget actions);

typedef ItemSubcategoryFilter = ({String prefix, String label});
