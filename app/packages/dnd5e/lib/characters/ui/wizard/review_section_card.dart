import 'package:material_ui/material_ui.dart';

import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';

class ReviewSectionCard extends StatelessWidget {
  const ReviewSectionCard({
    super.key,
    required this.step,
    required this.title,
    required this.lines,
    required this.error,
    required this.onEdit,
  });

  final WizardStep step;
  final String title;
  final List<String> lines;
  final String? error;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: Key('review-${step.name}'),
      shape: error == null
          ? null
          : RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: scheme.error, width: 2),
            ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall
                        ?.copyWith(color: error == null ? null : scheme.error),
                  ),
                  for (final line in lines) Text(line),
                  if (error != null)
                    Row(
                      key: Key('review-error-${step.name}'),
                      children: [
                        Icon(Icons.error_outline, size: 16, color: scheme.error),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(error!, style: TextStyle(color: scheme.error)),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            TextButton(
              key: Key('review-edit-${step.name}'),
              style: error == null ? null : TextButton.styleFrom(foregroundColor: scheme.error),
              onPressed: onEdit,
              child: Text(context.l5e.wizardReviewEdit),
            ),
          ],
        ),
      ),
    );
  }
}
