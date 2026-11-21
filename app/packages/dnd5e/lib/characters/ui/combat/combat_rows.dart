import 'package:flutter/material.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/textures.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart';

import '../../../catalog/ui/reference_sheet.dart';
import '../../../ui/action_type.dart';
import 'combat_support.dart';

/// One row of the combat view: an icon, the name (reading face, bold) with
/// what it costs on the
/// turn ([actionKind]) and what it spends ([cost]), one line saying what it
/// does ([subtitle], at most three lines with "Ver más"), the info button ([info]) and the action on the right
/// ([action]). [details] go below, aligned with the text (rolls, toggles,
/// facts); [actions] is a wrap of extra buttons aligned to the right, across
/// the full width. With
/// large text ([inlineActionMaxScale]) or a narrow row ([inlineActionMinWidth])
/// the [action] joins that wrap, so the name and its chip keep the width.
class CombatActionRow extends StatelessWidget {
  const CombatActionRow({
    super.key,
    required this.title,
    this.original,
    this.icon,
    this.actionKind,
    this.actionLabel,
    this.cost,
    this.costKey,
    this.badge,
    this.subtitle,
    this.subtitleKey,
    this.info,
    this.action,
    this.actions = const [],
    this.details = const [],
  });

  final String title;

  /// The SRD name when [title] translates it ("Second Wind"), attenuated
  /// after the title ([OriginalNameSuffix], ADR 0013).
  final String? original;
  final AppIcons? icon;

  /// What using it costs on the turn; null hides the chip.
  final ActionKind? actionKind;

  /// Text of the chip instead of the kind's label ("10 minutos").
  final String? actionLabel;

  /// What it spends or has left ("1 ki", "2 / 3", "1/descanso largo").
  final String? cost;
  final Key? costKey;

  /// A value next to the name (the attack bonus with its breakdown).
  final Widget? badge;
  final String? subtitle;
  final Key? subtitleKey;

  /// Usually a [DetailInfoButton] or a [FeatureInfoButton].
  final Widget? info;

  /// The main button, on the right.
  final Widget? action;

  /// More buttons, below and aligned to the right.
  final List<Widget> actions;
  final List<Widget> details;

  /// Widest share of the row the [action] may take.
  static const actionShare = 0.45;

  /// Text scale above which the [action] moves to the [actions] wrap.
  static const inlineActionMaxScale = 1.15;

  /// Row width below which the [action] moves to the [actions] wrap.
  static const inlineActionMinWidth = 200.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final indent = icon == null ? 0.0 : 32.0;
    final kind = actionKind;
    // The name in the reading face, bold: the display face is for the name of
    // the character and the section headers.
    final titleStyle = theme.textTheme.titleMedium?.copyWith(
      fontFamily: theme.textTheme.bodyLarge?.fontFamily,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    );
    final heading = Wrap(
      spacing: 8,
      runSpacing: 2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(title, style: titleStyle),
        if (OriginalNameSuffix.differs(title, original)) OriginalNameSuffix(original!),
        if (kind != null) ActionTypeChip(kind, label: actionLabel, compact: true),
        if (cost != null)
          Text(cost!, key: costKey, style: numericStyle(theme.textTheme.labelMedium)),
        ?badge,
      ],
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final action = this.action;
          final inline =
              action != null &&
              MediaQuery.textScalerOf(context).scale(1) <= inlineActionMaxScale &&
              constraints.maxWidth >= inlineActionMinWidth;
          // The primary action leads the row it moves to: attack before damage.
          final below = [if (action != null && !inline) action, ...actions];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (icon != null)
                    Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: AppIcon(icon!, size: 24, color: theme.colorScheme.primary),
                    ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        heading,
                        if (subtitle != null)
                          Padding(
                            padding: const EdgeInsets.only(top: 2),
                            child: ClampedDescription(
                              subtitle!,
                              title: title,
                              textKey: subtitleKey,
                              style: muted,
                            ),
                          ),
                      ],
                    ),
                  ),
                  ?info,
                  if (inline)
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: constraints.maxWidth * actionShare),
                        child: action,
                      ),
                    ),
                ],
              ),
              if (details.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(left: indent, top: 4),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: details),
                ),
              // Aligned to the end, the buttons take the full width of the row.
              if (below.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 6),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      alignment: WrapAlignment.end,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: below,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

/// A titled group of [CombatActionRow]s in one rune card, separated by thin
/// rules. [leading] goes before the title (the class icon); [trailing] after
/// the rule. Nothing is drawn when [children] is empty.
class CombatGroup extends StatelessWidget {
  const CombatGroup({
    super.key,
    required this.title,
    required this.children,
    this.leading,
    this.trailing,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (leading == null)
          SectionHeader(title, padding: combatSectionPadding, trailing: trailing)
        else
          Padding(
            padding: combatSectionPadding,
            child: Row(
              children: [
                leading!,
                const SizedBox(width: 8),
                Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
                ?trailing,
              ],
            ),
          ),
        RuneCard(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < children.length; i++) ...[
                if (i > 0) const Divider(height: 1),
                children[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// [text] cut to [maxLines] lines with an ellipsis; when it does not fit, a
/// "Ver más" of 48 dp (key `<textKey>-more`, or `description-more`) opens the
/// whole text, titled [title], in [showRulesTextSheet]. Long descriptions of
/// content packs (features of thousands of characters) never make a card
/// grow: its buttons and uses stay in view.
class ClampedDescription extends StatelessWidget {
  const ClampedDescription(
    this.text, {
    super.key,
    required this.title,
    this.textKey,
    this.style,
    this.maxLines = 3,
    this.fullText,
  });

  final String text;

  /// The text the sheet shows when it is more than [text] (a spell summed up
  /// by its first paragraph); "Ver más" is then always offered.
  final String? fullText;
  final String title;
  final Key? textKey;
  final TextStyle? style;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    final style = this.style ?? Theme.of(context).textTheme.bodySmall;
    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: text, style: style),
          maxLines: maxLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final full = fullText;
        final cut = painter.didExceedMaxLines || (full != null && full.trim() != text.trim());
        painter.dispose();
        final shown = Text(
          text,
          key: textKey,
          style: style,
          maxLines: maxLines,
          overflow: TextOverflow.ellipsis,
        );
        if (!cut) return shown;
        final moreKey = textKey is ValueKey<String>
            ? Key('${(textKey! as ValueKey<String>).value}-more')
            : const Key('description-more');
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            shown,
            TextButton(
              key: moreKey,
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 48),
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
              onPressed: () => showRulesTextSheet(context, title, full ?? text),
              child: const Text('Ver más'),
            ),
          ],
        );
      },
    );
  }
}

/// Bottom sheet with the rules text of something the catalog has no page for
/// (an option, a feat, a racial trait of a content pack, a long description):
/// the reference sheet ([showReferenceSheet]) keyed `rules-text-sheet`, one
/// paragraph per blank line of [text].
Future<void> showRulesTextSheet(BuildContext context, String title, String text) =>
    showReferenceSheet(
      context,
      title: title,
      description: text.split('\n\n'),
      sheetKey: const Key('rules-text-sheet'),
      emptyText: 'Sin descripción.',
    );
