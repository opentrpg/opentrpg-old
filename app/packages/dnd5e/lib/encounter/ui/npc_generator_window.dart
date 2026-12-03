import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';

import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/data/models.dart' show RaceSummary;
import '../../l10n/dnd5e_l10n.dart';
import '../domain/npc_names.dart';
import '../encounter_controller.dart';
import 'npc_generator_actions.dart';

class NpcGeneratorWindow extends ConsumerStatefulWidget {
  const NpcGeneratorWindow({super.key, required this.campaignId, this.generator});

  final String campaignId;

  final NpcNameGenerator? generator;

  @override
  ConsumerState<NpcGeneratorWindow> createState() => _NpcGeneratorWindowState();
}

class _NpcGeneratorWindowState extends ConsumerState<NpcGeneratorWindow>
    with NpcGeneratorActions<NpcGeneratorWindow> {
  @override
  String get campaignId => widget.campaignId;

  NpcNameGenerator? _names;

  @override
  NpcNameGenerator get names => _names ??=
      widget.generator ??
      NpcNameGenerator(ref.read(npcNameTablesProvider(campaignId)).requireValue);

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(racesProvider(campaignId));
    if (!ref.watch(npcNamesAvailableProvider(campaignId))) return const SizedBox.shrink();
    return async.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(racesProvider(campaignId)),
          child: Text(context.l5e.npcGeneratorRacesError),
        ),
      ),
      data: (all) {
        final races = [
          for (final r in all)
            if (names.covers(r.index)) r,
        ];
        if (races.isEmpty) {
          return Center(child: Text(context.l5e.npcGeneratorNoRaces));
        }
        if (raceIndex == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && raceIndex == null) generate(races);
          });
        }
        return _form(context, races);
      },
    );
  }

  Widget _form(BuildContext context, List<RaceSummary> races) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final fighting =
        ref.watch(encounterControllerProvider(campaignId)).value?.combatants.isNotEmpty ?? false;
    final tokens = context.tokens;
    final race = races.any((r) => r.index == raceIndex) ? raceIndex : null;
    return ListView(
      key: const Key('npc-generator'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: TextField(
                key: const Key('npc-generator-name'),
                controller: nameField,
                style: theme.textTheme.titleLarge,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(labelText: l.npcGeneratorName),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              key: const Key('npc-generator-again'),
              tooltip: raceLocked ? l.npcGeneratorAgainLocked : l.npcGeneratorAgain,
              onPressed: () => generate(races),
              icon: const AppIcon(AppIcons.dice),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                key: const Key('npc-generator-race'),
                initialValue: race,
                isExpanded: true,
                decoration: InputDecoration(labelText: l.npcGeneratorRace),
                items: [
                  for (final r in races)
                    DropdownMenuItem(
                      key: Key('npc-generator-race-${r.index}'),
                      value: r.index,
                      child: Text(r.displayName, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => raceIndex = v),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              key: const Key('npc-generator-lock'),
              tooltip: raceLocked ? l.npcGeneratorUnlock : l.npcGeneratorLock,
              isSelected: raceLocked,
              onPressed: () => setState(() => raceLocked = !raceLocked),
              icon: Icon(Icons.lock_open, color: tokens.boneMuted),
              selectedIcon: Icon(Icons.lock, color: tokens.arcane),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          l.npcGeneratorLater,
          style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
        ),
        const SizedBox(height: 16),
        OfflineAware(
          builder: (context, canWrite) {
            final ready = canWrite && !saving && race != null && nameField.text.trim().isNotEmpty;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: const Key('npc-generator-save'),
                  onPressed: ready ? () => save(races) : null,
                  icon: saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: Text(l.npcGeneratorSave),
                ),
                if (fighting)
                  OutlinedButton.icon(
                    key: const Key('npc-generator-save-join'),
                    onPressed: ready ? () => save(races, join: true) : null,
                    icon: const AppIcon(AppIcons.sword),
                    label: Text(l.npcGeneratorSaveJoin),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
