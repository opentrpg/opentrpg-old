import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show ProviderListenable;

import '../../features/items/data/models.dart';
import '../alerts/alert_kind.dart';
import '../characters/models.dart';
import '../theme/icons.dart';

typedef ProviderReader = T Function<T>(ProviderListenable<T> provider);

@immutable
class SheetTab {
  const SheetTab({
    required this.id,
    required this.label,
    required this.icon,
    required this.builder,
  });

  final AppIcons icon;

  final String id;

  final String label;
  final WidgetBuilder builder;

  Key get tabKey => Key('tab-$id');
}

@immutable
class CompendiumTab {
  const CompendiumTab({
    required this.id,
    required this.label,
    required this.icon,
    required this.builder,
  });

  final AppIcons icon;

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

typedef TableCharacter = ({String id, String name, String detail});

String characterOptionLabel(String name, String detail) =>
    detail.isEmpty ? name : '$name · $detail';

@immutable
class CampaignEventNotice {
  const CampaignEventNotice({
    required this.id,
    required this.text,
    this.icon,
    this.openSession = false,
    this.alert,
    this.key,
    this.inApp = true,
  });

  final String id;
  final String text;
  final AppIcons? icon;
  final bool openSession;
  final AlertKind? alert;
  final String? key;
  final bool inApp;
}

typedef PartyColumnsBuilder = Widget Function(Widget roster, Widget actions);

typedef ItemSubcategoryFilter = ({String prefix, String label});
