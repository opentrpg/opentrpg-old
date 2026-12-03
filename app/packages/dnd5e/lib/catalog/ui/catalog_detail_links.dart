import 'package:material_ui/material_ui.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../data/models.dart' hide Page;
import 'background_detail_page.dart';
import 'beast_page.dart';
import 'class_detail_page.dart';
import 'feature_detail_page.dart';
import 'item_detail_page.dart';
import 'option_detail_page.dart';
import 'race_detail_page.dart';
import 'rule_page.dart';
import 'spell_detail_page.dart';

Future<void> openSpellDetail(BuildContext context, String index) =>
    _open(context, SpellDetailPage(index: index));

Future<void> openItemDetail(BuildContext context, String templateId) =>
    _open(context, ItemDetailPage(id: templateId));

Future<void> openRaceDetail(BuildContext context, String index) =>
    _open(context, RaceDetailPage(index: index));

Future<void> openSubraceDetail(BuildContext context, Subrace subrace, {String? raceName}) =>
    _open(context, SubraceDetailPage(subrace: subrace, raceName: raceName));

Future<void> openBackgroundDetail(BuildContext context, Background background) =>
    _open(context, BackgroundDetailPage(background: background));

Future<void> openClassDetail(BuildContext context, String index) =>
    _open(context, ClassDetailPage(index: index));

Future<void> openFeatureDetail(BuildContext context, String index) =>
    _open(context, FeatureDetailPage(index: index));

Future<void> openBeastDetail(BuildContext context, String index) =>
    _open(context, BeastPage(index: index));

Future<void> openOptionDetail(BuildContext context, String index) =>
    _open(context, OptionDetailPage(index: index));

Future<void> openRuleDetail(BuildContext context, String index) =>
    _open(context, RulePage(index: index));

Future<void> _open(BuildContext context, Widget page) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

class DetailInfoButton extends StatelessWidget {
  const DetailInfoButton({super.key, required this.onPressed, this.tooltip});

  final VoidCallback? onPressed;
  final String? tooltip;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.info_outline),
      tooltip: tooltip ?? context.l5e.catalogDetailTooltip,
      onPressed: onPressed,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: EdgeInsets.zero,
      iconSize: 20,
    );
  }
}
