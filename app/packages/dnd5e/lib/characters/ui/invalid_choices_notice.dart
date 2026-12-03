import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../../dnd5e_routes.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';

class InvalidChoicesNotice extends StatelessWidget {
  const InvalidChoicesNotice({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Card(
      key: const Key('invalid-choices-notice'),
      color: scheme.errorContainer,
      margin: const EdgeInsets.only(top: 4, bottom: 8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    character.invalidChoices.every((i) => i.packDisabled)
                        ? l.sheetInvalidNoticePack
                        : character.invalidChoices.every((i) => i.contentUpdated)
                        ? l.sheetInvalidNoticeContent
                        : character.invalidChoices.every((i) => i.linkedChanged)
                        ? l.sheetInvalidNoticeLinked
                        : l.sheetInvalidNoticeRequirements,
                    style: theme.textTheme.titleSmall?.copyWith(color: scheme.onErrorContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            for (final invalid in character.invalidChoices)
              Text(
                '${invalid.item.name}: ${invalid.displayReasonOf(l)}',
                key: Key('invalid-choice-${invalid.item.index}'),
                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onErrorContainer),
              ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                key: const Key('invalid-choices-open'),
                onPressed: () => context.push(Dnd5eRoutes.invalidChoices(character.id)),
                child: Text(l.sheetInvalidNoticeReplace),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
