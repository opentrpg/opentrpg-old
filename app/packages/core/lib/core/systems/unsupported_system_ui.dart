import 'package:flutter/widgets.dart';

import '../../features/items/data/models.dart';
import '../../features/items/domain/items_format.dart' show formatPlainNumber;
import '../../l10n/core_l10n.dart';
import '../../l10n/device_locale.dart';
import '../characters/models.dart';
import 'game_system_ui.dart';
import 'unsupported_system_capabilities.dart';
import 'unsupported_system_defaults.dart';
import 'unsupported_system_notice.dart';
import '../theme/icons.dart';

export 'unsupported_system_notice.dart';

class UnsupportedSystemUi extends GameSystemUi
    with UnsupportedSystemDefaults, UnsupportedSystemCapabilities {
  const UnsupportedSystemUi(this.id);

  @override
  final String id;

  @override
  String get name => id;

  String get notice => lookupCoreLocalizations(deviceLocale()).unsupportedSystemNotice(id);

  CoreLocalizations get _strings => lookupCoreLocalizations(deviceLocale());

  Widget _notice() => UnsupportedSystemNotice(systemId: id);

  @override
  String characterClassLevel(CharacterSummary summary) => '';

  @override
  Widget combatView(
    BuildContext context,
    CharacterDetail character, {
    required bool canEdit,
    bool isDm = false,
    bool inSession = false,
    Widget? scrollingHeader,
  }) {
    final body = inSession
        ? ListView(
            key: const Key('player-combat'),
            padding: const EdgeInsets.fromLTRB(12, 4, 12, 32),
            children: [_notice()],
          )
        : _notice();
    if (scrollingHeader == null) return body;
    return Column(
      children: [
        scrollingHeader,
        Expanded(child: body),
      ],
    );
  }

  @override
  List<SheetTab> detailTabs(
    CharacterDetail character, {
    required bool canEdit,
    bool isDm = false,
  }) => [
    SheetTab(
      id: 'sheet',
      icon: AppIcons.scroll,
      label: _strings.unsupportedSystemSheetTab,
      builder: (_) => _notice(),
    ),
  ];

  @override
  List<CompendiumTab> compendiumTabs() => [
    CompendiumTab(id: 'unsupported', icon: AppIcons.book, label: name, builder: (_) => _notice()),
  ];

  @override
  List<ItemFact> itemFacts(EffectiveItem item) => [
    (
      label: _strings.unsupportedSystemWeight,
      value: item.weight == null ? '—' : formatWeight(item.weight!),
      fields: const ['weight'],
    ),
  ];

  @override
  String formatWeight(double weight) => formatPlainNumber(weight);

  @override
  String formatWeightAmount(double weight) => formatPlainNumber(weight);

  @override
  Widget partyPanel(BuildContext context, String campaignId, {PartyColumnsBuilder? columns}) =>
      columns == null ? _notice() : columns(_notice(), const SizedBox.shrink());

  @override
  String get moneyInputUnit => _strings.unsupportedSystemMoneyUnit;
}
