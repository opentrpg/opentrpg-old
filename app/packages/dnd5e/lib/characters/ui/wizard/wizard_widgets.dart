import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/theme/components.dart' show optionTitleStyle;
import 'package:opentrpg_core/core/ui/source_chip.dart';

import '../../../catalog/data/models.dart' show AbilityBonus;
import '../../../catalog/domain/catalog_format.dart';
import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../l10n/dnd5e_l10n.dart';

const stepPadding = EdgeInsets.fromLTRB(16, 8, 16, 16);

String bonusesText(Dnd5eLocalizations l, List<AbilityBonus> bonuses) => bonuses
    .map((b) => '${abilityLabel(l, b.ability)} ${b.bonus >= 0 ? '+' : ''}${b.bonus}')
    .join(', ');

class WizardLoadError extends StatelessWidget {
  const WizardLoadError({super.key, required this.error, required this.onRetry});

  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(describeApiError(error), textAlign: TextAlign.center),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh),
            label: Text(context.l5e.wizardRetry),
          ),
        ],
      ),
    ),
  );
}

class WizardInlineError extends StatelessWidget {
  const WizardInlineError({super.key, required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
      ),
      TextButton(onPressed: onRetry, child: Text(context.l5e.wizardRetry)),
    ],
  );
}

class WizardChoiceCard extends StatelessWidget {
  const WizardChoiceCard({
    super.key,
    required this.selected,
    required this.title,
    required this.onTap,
    this.lines = const [],
    this.leading,
    this.accent,
    this.source,
    this.onInfo,
    this.infoKey,
  });

  final bool selected;

  final VoidCallback? onInfo;
  final Key? infoKey;
  final String title;

  final String? source;
  final List<String> lines;
  final Widget? leading;
  final Color? accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = accent ?? theme.colorScheme.primary;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: selected ? color : theme.colorScheme.outlineVariant,
          width: selected ? 2 : 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              if (leading != null) ...[leading!, const SizedBox(width: 12)],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: NameWithSource(title, source, style: optionTitleStyle(context)),
                        ),
                        if (onInfo != null) DetailInfoButton(key: infoKey, onPressed: onInfo!),
                        if (selected) Icon(Icons.check_circle, color: color),
                      ],
                    ),
                    for (final line in lines.where((l) => l.isNotEmpty))
                      Text(line, style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
