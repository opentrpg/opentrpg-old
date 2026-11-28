import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/router/app_router.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';
import 'package:opentrpg_core/core/theme/icons.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';
import 'package:opentrpg_core/features/characters/data/characters_repository.dart';
import 'package:opentrpg_core/features/desktop/data/desktop_workspace.dart';

import '../../catalog/data/catalog_controllers.dart';
import '../../catalog/data/models.dart' show RaceSummary;
import '../../characters/dnd5e_characters_repository.dart';
import '../../characters/models.dart' show SheetPatch;
import '../../session/party_controller.dart';
import '../domain/npc_names.dart';
import '../encounter_controller.dart';

/// "PNJ rápido" of the wheel of the table: a name and a race, made up at
/// once; "Otro" makes another pair (with the race locked, only another
/// name). Both can be changed by hand. "Guardar" creates the NPC in the
/// campaign (no owner) with that race and activates it at once (an NPC
/// without a class enters play with the hit points of a commoner, decided by
/// the server); the rest of the sheet (class, place, abilities, the choices
/// of the race) is left for later, from its sheet. Active, it is in the
/// party: "+ PNJ" of the initiative offers it.
///
/// With a fight going on, "Guardar y sumar al combate" also adds it to the
/// initiative. The message offers to open the sheet.
class NpcGeneratorWindow extends ConsumerStatefulWidget {
  const NpcGeneratorWindow({super.key, required this.campaignId, this.generator});

  final String campaignId;

  /// Injected by the tests, for names that do not change.
  final NpcNameGenerator? generator;

  @override
  ConsumerState<NpcGeneratorWindow> createState() => _NpcGeneratorWindowState();
}

class _NpcGeneratorWindowState extends ConsumerState<NpcGeneratorWindow> {
  late final NpcNameGenerator _names = widget.generator ?? NpcNameGenerator();
  final _name = TextEditingController();
  String? _raceIndex;
  bool _raceLocked = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// A new name and, unless it is locked, a new race among [races].
  void _generate(List<RaceSummary> races) {
    final keep = _raceLocked && races.any((r) => r.index == _raceIndex);
    final race = keep ? _raceIndex : _names.pickOf(races)?.index;
    if (race == null) return;
    setState(() {
      _raceIndex = race;
      _name.text = _names.name(race);
    });
  }

  Future<void> _save(List<RaceSummary> races, {bool join = false}) async {
    final name = _name.text.trim();
    final race = _raceIndex;
    if (name.isEmpty || race == null || _saving) return;
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _saving = true);
    try {
      final created = await ref
          .read(charactersRepositoryProvider)
          .create(widget.campaignId, name: name, owner: (userId: null));
      // The race by the same way as the wizard; the DM saves without approval.
      try {
        await ref
            .read(dnd5eCharactersRepositoryProvider)
            .patchSheet(created.id, SheetPatch(raceIndex: race));
        // Only an active character is in the party ("+ PNJ", Personajes).
        await ref.read(charactersRepositoryProvider).activate(created.id);
        if (join) {
          await ref
              .read(encounterControllerProvider(widget.campaignId).notifier)
              .addCharacter(created.id);
        }
      } finally {
        // Whatever happened, the lists show the new NPC (a draft, if it stopped half way).
        ref
          ..invalidate(partyControllerProvider(widget.campaignId))
          ..invalidate(campaignCharactersControllerProvider(widget.campaignId))
          ..invalidate(characterControllerProvider);
      }
      showAppMessageWith(
        messenger,
        join ? 'Guardado y sumado al combate: $name' : 'Guardado: $name',
        key: const Key('npc-generator-saved'),
        persist: false,
        action: SnackBarAction(
          label: 'Abrir hoja',
          onPressed: () {
            if (mounted) {
              openLocation(context, AppRoutes.character(created.id), newTab: true);
            }
          },
        ),
      );
      if (!mounted) return;
      setState(() => _saving = false);
      _generate(races);
    } catch (error) {
      showAppMessageWith(messenger, describeCharacterError(error));
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(racesProvider(widget.campaignId));
    return async.when(
      skipLoadingOnReload: true,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, _) => Center(
        child: TextButton(
          onPressed: () => ref.invalidate(racesProvider(widget.campaignId)),
          child: const Text('No se pudieron cargar las razas. Reintentar'),
        ),
      ),
      data: (races) {
        if (races.isEmpty) {
          return const Center(child: Text('La campaña no tiene razas disponibles.'));
        }
        // The first NPC, as soon as the races arrive.
        if (_raceIndex == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _raceIndex == null) _generate(races);
          });
        }
        return _form(context, races);
      },
    );
  }

  Widget _form(BuildContext context, List<RaceSummary> races) {
    final theme = Theme.of(context);
    final fighting =
        ref.watch(encounterControllerProvider(widget.campaignId)).value?.combatants.isNotEmpty ??
        false;
    final tokens = context.tokens;
    final race = races.any((r) => r.index == _raceIndex) ? _raceIndex : null;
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
                controller: _name,
                style: theme.textTheme.titleLarge,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(labelText: 'Nombre'),
                onChanged: (_) => setState(() {}),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filledTonal(
              key: const Key('npc-generator-again'),
              tooltip: _raceLocked ? 'Otro nombre' : 'Otro nombre y otra raza',
              onPressed: () => _generate(races),
              icon: const AppIcon(AppIcons.d20),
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
                decoration: const InputDecoration(labelText: 'Raza'),
                items: [
                  for (final r in races)
                    DropdownMenuItem(
                      key: Key('npc-generator-race-${r.index}'),
                      value: r.index,
                      child: Text(r.displayName, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) => setState(() => _raceIndex = v),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              key: const Key('npc-generator-lock'),
              tooltip: _raceLocked ? 'Raza fija: "Otro" solo cambia el nombre' : 'Fijar la raza',
              isSelected: _raceLocked,
              onPressed: () => setState(() => _raceLocked = !_raceLocked),
              icon: Icon(Icons.lock_open, color: tokens.boneMuted),
              selectedIcon: Icon(Icons.lock, color: tokens.arcane),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'La clase, el lugar y el resto se completan después, en su hoja.',
          style: theme.textTheme.bodySmall?.copyWith(color: tokens.boneMuted),
        ),
        const SizedBox(height: 16),
        OfflineAware(
          builder: (context, canWrite) {
            final ready = canWrite && !_saving && race != null && _name.text.trim().isNotEmpty;
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  key: const Key('npc-generator-save'),
                  onPressed: ready ? () => _save(races) : null,
                  icon: _saving
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save_outlined),
                  label: const Text('Guardar'),
                ),
                if (fighting)
                  OutlinedButton.icon(
                    key: const Key('npc-generator-save-join'),
                    onPressed: ready ? () => _save(races, join: true) : null,
                    icon: const AppIcon(AppIcons.sword),
                    label: const Text('Guardar y sumar al combate'),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
