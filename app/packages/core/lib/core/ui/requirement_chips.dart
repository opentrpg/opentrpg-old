import 'package:material_ui/material_ui.dart';

import '../../l10n/core_l10n.dart';
import '../requirements/requirement.dart';
import '../theme/tokens.dart';
import 'requirement_text.dart';

export 'conditioned_entry.dart';
export 'requirement_lines.dart';
export 'requirement_text.dart';

class RequirementChips extends StatelessWidget {
  const RequirementChips(this.requirements, {super.key, this.keyPrefix, required this.gm});

  final List<Requirement> requirements;

  final String gm;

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
          RequirementChip(requirements[i], key: Key('$prefix-$i'), gm: gm),
      ],
    );
  }
}

class RequirementChip extends StatelessWidget {
  const RequirementChip(this.requirement, {super.key, required this.gm});

  final Requirement requirement;

  final String gm;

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
      label: requirementSemantics(requirement, gm, context.l10n),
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
            Flexible(
              child: Text(
                requirementText(requirement, gm, context.l10n),
                style: style,
                softWrap: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
