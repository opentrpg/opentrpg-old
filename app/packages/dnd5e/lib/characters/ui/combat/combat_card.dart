import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/theme/typography.dart';
import 'package:opentrpg_core/core/ui/detail_text.dart' show NameWithOriginal;

import '../../../catalog/ui/catalog_detail_links.dart' show DetailInfoButton, openFeatureDetail;
import '../../../l10n/dnd5e_l10n.dart';
import '../../../ui/action_type.dart';

class CombatCard extends StatelessWidget {
  const CombatCard({
    super.key,
    this.title,
    this.original,
    this.trailing,
    this.actionKind,
    this.featureIndex,
    required this.child,
  });

  final String? title;
  final String? original;
  final Widget? trailing;

  final String? featureIndex;

  final ActionKind? actionKind;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return StyledCard(
      margin: const EdgeInsets.symmetric(vertical: 6),
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  Expanded(
                    child: NameWithOriginal(
                      title!,
                      original: original,
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  if (featureIndex case final index?) FeatureInfoButton(index: index),
                  ?trailing,
                ],
              ),
            ),
          if (actionKind != null)
            Padding(padding: const EdgeInsets.only(bottom: 8), child: ActionTypeChip(actionKind!)),
          child,
        ],
      ),
    );
  }
}

const combatSectionPadding = EdgeInsets.only(top: 16, bottom: 4);

TextStyle? numericStyle(TextStyle? style) =>
    style == null ? AppTypography.numeric : style.merge(AppTypography.numeric);

class FeatureInfoButton extends StatelessWidget {
  const FeatureInfoButton({super.key, required this.index});

  final String index;

  @override
  Widget build(BuildContext context) => DetailInfoButton(
    key: Key('feature-info-$index'),
    tooltip: context.l5e.featureInfoTooltip,
    onPressed: () => openFeatureDetail(context, index),
  );
}

class CombatWide extends InheritedWidget {
  const CombatWide({super.key, required this.wide, required super.child});

  final bool wide;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<CombatWide>()?.wide ?? false;

  @override
  bool updateShouldNotify(CombatWide oldWidget) => oldWidget.wide != wide;
}
