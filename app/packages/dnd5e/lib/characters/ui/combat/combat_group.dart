import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/textures.dart';

import 'combat_support.dart';

class CombatGroup extends StatelessWidget {
  const CombatGroup({
    super.key,
    required this.title,
    required this.children,
    this.leading,
    this.trailing,
    this.stripe,
  });

  final String title;
  final Widget? leading;
  final Widget? trailing;
  final Color? stripe;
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
          stripe: stripe,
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
