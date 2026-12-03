import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';

class LinkedChoiceLine extends StatelessWidget {
  const LinkedChoiceLine({super.key, required this.link, required this.source, this.value});

  final ChoiceLink link;
  final String source;
  final String? value;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final text = switch ((link.isSame, value)) {
      (true, final v?) => l.linkedChoiceSame(v, source),
      (true, null) => l.linkedChoiceSamePending(source),
      (false, _?) => l.linkedChoiceWithin(source),
      (false, null) => l.linkedChoiceWithinPending(source),
    };
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            link.isSame ? Icons.lock_outline : Icons.account_tree_outlined,
            size: 18,
            color: context.tokens.boneMuted,
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}
