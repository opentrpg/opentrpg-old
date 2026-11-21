// Conditions of an element in a card (phase 38): the requirements, the trigger
// line, the uses and the "Disponibles ahora" filter. Generic for every game
// system: the module evaluates on the server and passes the results here.

import 'package:flutter/material.dart';

import '../requirements/requirement.dart';
import '../theme/tokens.dart';
import '../theme/typography.dart';
import 'detail_widgets.dart';
import 'stat_value.dart';

/// Visible text of a requirement chip. The four states read apart without
/// color: "Nivel 5" (with a check mark), "Falta: Nivel 5 (tienes 3)",
/// "Nivel 5 · Lo decide el DM" and "Nivel 5 · Sin datos".
String requirementText(Requirement requirement) {
  final label = requirement.label;
  return switch (requirement.state) {
    RequirementState.met => label,
    RequirementState.unmet =>
      requirement.reason == null
          ? 'Falta: $label'
          : 'Falta: $label (${_lowerFirst(requirement.reason!)})',
    RequirementState.judged => '$label · Lo decide el DM',
    RequirementState.unknown => '$label · Sin datos',
  };
}

/// What a screen reader says for a requirement ("Cumple: Nivel 5").
String requirementSemantics(Requirement requirement) => switch (requirement.state) {
  RequirementState.met => 'Cumple: ${requirement.label}',
  RequirementState.unmet => requirementText(requirement),
  RequirementState.judged => 'Lo decide el DM: ${requirement.label}',
  RequirementState.unknown => 'Sin datos: ${requirement.label}',
};

String _lowerFirst(String text) =>
    text.isEmpty ? text : '${text[0].toLowerCase()}${text.substring(1)}';

/// The requirements of an element as chips that wrap, never cut: met with a
/// check mark in `mossText`, unmet with a cross and "Falta: …" in `bloodText`,
/// judged with a question mark and "Lo decide el DM" in `arcaneText`, and
/// unknown with a dash and "Sin datos" in the muted text color (an unknown
/// requirement never reads as unmet). Nothing is drawn without requirements.
class RequirementChips extends StatelessWidget {
  const RequirementChips(this.requirements, {super.key, this.keyPrefix});

  final List<Requirement> requirements;

  /// Prefix of the chip keys (`<prefix>-<i>`), `requirement` by default.
  final String? keyPrefix;

  @override
  Widget build(BuildContext context) {
    if (requirements.isEmpty) return const SizedBox.shrink();
    final prefix = keyPrefix ?? 'requirement';
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (var i = 0; i < requirements.length; i++)
          RequirementChip(requirements[i], key: Key('$prefix-$i')),
      ],
    );
  }
}

/// One requirement (see [RequirementChips]).
class RequirementChip extends StatelessWidget {
  const RequirementChip(this.requirement, {super.key});

  final Requirement requirement;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final (IconData icon, Color color) = switch (requirement.state) {
      RequirementState.met => (Icons.check, tokens.mossText),
      RequirementState.unmet => (Icons.close, tokens.bloodText),
      RequirementState.judged => (Icons.question_mark, tokens.arcaneText),
      RequirementState.unknown => (Icons.remove, theme.colorScheme.onSurfaceVariant),
    };
    final style = theme.textTheme.labelMedium?.copyWith(color: color, letterSpacing: 0);
    return Semantics(
      container: true,
      label: requirementSemantics(requirement),
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: color.withValues(alpha: 0.6)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 1, right: 4),
              child: Icon(icon, size: 16, color: color),
            ),
            Flexible(child: Text(requirementText(requirement), style: style, softWrap: true)),
          ],
        ),
      ),
    );
  }
}

/// "Se activa: …": the trigger of an element under its title, in the
/// arcane text color. Never clipped (the server sends it as one line of at
/// most 160 characters; with large text it wraps instead of being cut).
class TriggerLine extends StatelessWidget {
  const TriggerLine(this.trigger, {super.key});

  final String trigger;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tokens = context.tokens;
    final base = theme.textTheme.bodySmall;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'Se activa: ',
            style: base?.copyWith(color: tokens.arcaneText, fontWeight: FontWeight.w700),
          ),
          TextSpan(
            text: trigger,
            style: base?.copyWith(color: theme.colorScheme.onSurface),
          ),
        ],
      ),
      softWrap: true,
    );
  }
}

/// "Usos: 2 de 3 · Descanso largo": what is left of an element's uses, the
/// maximum with its breakdown one tap away ([StatValue]) and the recharge
/// as [rechargeLabel] names it (the system knows its ids).
class ElementUsesLine extends StatelessWidget {
  const ElementUsesLine({
    super.key,
    required this.uses,
    required this.title,
    this.rechargeLabel,
    this.statKey = 'uses',
  });

  final ElementUses uses;

  /// Title of the breakdown sheet (the element's name).
  final String title;
  final String Function(String recharge)? rechargeLabel;
  final String statKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodySmall?.merge(AppTypography.numeric);
    final recharge = rechargeLabel?.call(uses.recharge) ?? uses.recharge;
    final max = '${uses.max}';
    // One line of text that wraps as text: the maximum is a widget only when
    // it has a breakdown to open, inline and without side padding.
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: 'Usos: ${uses.current} de '),
          if (uses.maxBreakdown == null)
            TextSpan(text: max)
          else
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              // The span already scales the widget with the text.
              child: MediaQuery.withNoTextScaling(
                child: StatValue(
                  statKey: statKey,
                  text: max,
                  title: 'Usos de $title',
                  breakdown: uses.maxBreakdown,
                  style: style,
                  inline: true,
                ),
              ),
            ),
          if (recharge.isNotEmpty) TextSpan(text: ' · $recharge'),
        ],
      ),
      key: Key('$statKey-line'),
      style: style,
    );
  }
}

/// The "Disponibles ahora" filter of a long list (features, options
/// and the like), next to its search field: a 48 dp filter chip.
class AvailableNowFilter extends StatelessWidget {
  const AvailableNowFilter({
    super.key = const Key('available-now'),
    required this.selected,
    required this.onChanged,
  });

  final bool selected;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => FilterChip(
    label: const Text('Disponibles ahora'),
    selected: selected,
    materialTapTargetSize: MaterialTapTargetSize.padded,
    onSelected: onChanged,
  );
}

/// An element of a list with its conditions (phase 38): the [title] (and
/// [subtitle]), the trigger line, the requirement chips, the uses, the
/// [description] (a clamped one, phase 37) and the [action]. When a
/// requirement is unmet the entry is not hidden: the title, subtitle and
/// description are dimmed, the chips keep their contrast to say what is
/// missing, and the [action] is not shown. The requirements and the trigger
/// are never part of the clamped description.
class ConditionedEntry extends StatelessWidget {
  const ConditionedEntry({
    super.key,
    required this.title,
    this.originalTitle,
    this.subtitle,
    this.trigger,
    this.requirements = const [],
    this.uses,
    this.rechargeLabel,
    this.description,
    this.action,
    this.leading,
    this.trailing,
    this.keyPrefix,
  });

  final String title;

  /// The content's name when [title] translates it, attenuated after it.
  final String? originalTitle;
  final String? subtitle;
  final String? trigger;
  final List<Requirement> requirements;
  final ElementUses? uses;
  final String Function(String recharge)? rechargeLabel;
  final Widget? description;

  /// The use button, only shown while the element is available.
  final Widget? action;
  final Widget? leading;

  /// Next to the title (an info button).
  final Widget? trailing;

  /// Prefix of the inner keys (`<prefix>-requirement-<i>`, `<prefix>-trigger`).
  final String? keyPrefix;

  /// Opacity of the dimmed parts of an unavailable entry.
  static const dimmed = 0.6;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final available = isAvailableNow(requirements);
    final prefix = keyPrefix;
    Widget dim(Widget child) => available ? child : Opacity(opacity: dimmed, child: child);
    final titleStyle = theme.textTheme.titleSmall?.copyWith(
      fontFamily: theme.textTheme.bodyLarge?.fontFamily,
      fontWeight: FontWeight.w700,
      letterSpacing: 0,
    );
    return Semantics(
      container: true,
      hint: available ? null : 'No disponible ahora',
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (leading != null)
                  Padding(padding: const EdgeInsets.only(right: 8), child: dim(leading!)),
                Expanded(
                  child: dim(
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        NameWithOriginal(title, original: originalTitle, style: titleStyle),
                        if (subtitle != null)
                          Text(
                            subtitle!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                ?trailing,
              ],
            ),
            if (trigger != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: TriggerLine(trigger!, key: prefix == null ? null : Key('$prefix-trigger')),
              ),
            if (requirements.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: RequirementChips(
                  requirements,
                  keyPrefix: prefix == null ? null : '$prefix-requirement',
                ),
              ),
            if (uses != null && available)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: ElementUsesLine(
                  uses: uses!,
                  title: title,
                  rechargeLabel: rechargeLabel,
                  statKey: prefix == null ? 'uses' : '$prefix-uses',
                ),
              ),
            if (description != null)
              Padding(padding: const EdgeInsets.only(top: 4), child: dim(description!)),
            if (action != null && available)
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Align(alignment: AlignmentDirectional.centerEnd, child: action),
              ),
          ],
        ),
      ),
    );
  }
}
