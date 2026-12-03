import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';
import 'combat_support.dart';
import 'resource_actions.dart';

class ResourcePoolControl extends StatelessWidget {
  const ResourcePoolControl({
    super.key,
    required this.resource,
    required this.canEdit,
    required this.canRestore,
    required this.actions,
  });

  final CharacterResource resource;
  final bool canEdit;
  final bool canRestore;
  final ResourceActions actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l = context.l5e;
    final r = resource;
    final remaining = r.max - r.used;
    return Row(
      children: [
        IconButton.filledTonal(
          key: Key('resource-${r.id}-minus'),
          tooltip: l.resourcesSpendOne,
          onPressed: canEdit ? () => actions.spend(context) : null,
          icon: const Icon(Icons.remove),
        ),
        Expanded(
          child: InkWell(
            key: Key('resource-${r.id}-pool'),
            onTap: canEdit ? () => actions.editPool(context) : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                children: [
                  Text('$remaining / ${r.max}', style: numericStyle(theme.textTheme.titleMedium)),
                  const SizedBox(height: 4),
                  LinearProgressIndicator(
                    value: r.max == 0 ? 0 : remaining / r.max,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ],
              ),
            ),
          ),
        ),
        IconButton.filledTonal(
          key: Key('resource-${r.id}-plus'),
          tooltip: l.resourcesRestoreOne,
          onPressed: canRestore ? () => actions.restore(context) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
