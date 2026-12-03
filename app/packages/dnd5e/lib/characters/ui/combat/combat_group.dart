import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';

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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(title, padding: combatSectionPadding, leading: leading, trailing: trailing),
        StyledCard(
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
