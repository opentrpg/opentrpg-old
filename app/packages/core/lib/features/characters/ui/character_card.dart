import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart';
import '../../../core/router/app_router.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/theme/typography.dart';
import '../../../core/ui/adaptive_scaffold.dart';
import '../../../l10n/core_l10n.dart';

class CharacterCard extends ConsumerWidget {
  const CharacterCard({super.key, required this.character, this.canOpen = true});

  final CharacterSummary character;
  final bool canOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final c = character;
    final system = ref.watch(campaignSystemUiProvider(c.campaignId));
    final subtitle = system.rosterSubtitle(c);
    final hp = canOpen ? system.rosterStatus(c) : null;

    final selected = isListDetailSelected(context, c.id);
    return Card(
      key: Key('character-${c.id}'),
      clipBehavior: Clip.antiAlias,
      shape: selected
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(color: theme.colorScheme.primary, width: 2),
            )
          : null,
      child: InkWell(
        onTap: canOpen
            ? () => openListDetail(context, id: c.id, location: AppRoutes.character(c.id))
            : null,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(c.name, style: AppTypography.name(theme.textTheme.titleMedium)),
                  ),
                  if (c.ownerUserId == null) ...[
                    const SizedBox(width: 8),
                    Chip(
                      key: Key('character-npc-${c.id}'),
                      label: Text(l10n.characterCardNpc),
                      visualDensity: VisualDensity.compact,
                      padding: EdgeInsets.zero,
                      backgroundColor: theme.colorScheme.tertiaryContainer,
                      labelStyle: TextStyle(color: theme.colorScheme.onTertiaryContainer),
                    ),
                  ],
                  const SizedBox(width: 8),
                  Chip(
                    label: Text(c.status.label),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(subtitle, style: theme.textTheme.bodyMedium),
              const SizedBox(height: 4),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      c.ownerUserId == null
                          ? l10n.characterCardNoPlayer
                          : l10n.characterCardPlayer(
                              c.ownerDisplayName ?? l10n.characterCardUnknown,
                            ),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  if (hp != null) Text(hp, style: theme.textTheme.labelLarge),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
