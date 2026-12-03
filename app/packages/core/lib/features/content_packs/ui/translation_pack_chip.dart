import 'package:material_ui/material_ui.dart';

import '../../../l10n/core_l10n.dart';

class TranslationPackChip extends StatelessWidget {
  const TranslationPackChip({super.key, required this.language});

  final String? language;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        context.l10n.contentPacksTranslation(language ?? '?'),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(color: scheme.onTertiaryContainer),
      ),
    );
  }
}

String packNamesOf(Iterable<String> ids, Map<String, String> names) =>
    ids.map((id) => names[id] ?? id).join(', ');
