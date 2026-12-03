import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/network/api_error.dart';
import 'package:opentrpg_core/core/ui/offline_widgets.dart';
import 'package:opentrpg_core/features/characters/data/characters_controller.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../dnd5e_characters_controller.dart';
import '../models.dart';
import 'prepare_class_section.dart';
import 'prepare_spells_actions.dart';

class PrepareSpellsPage extends ConsumerStatefulWidget {
  const PrepareSpellsPage({super.key, required this.characterId});

  final String characterId;

  @override
  ConsumerState<PrepareSpellsPage> createState() => _PrepareSpellsPageState();
}

class _PrepareSpellsPageState extends ConsumerState<PrepareSpellsPage> with PrepareSpellsActions {
  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final detail = ref.watch(characterControllerProvider(widget.characterId));
    final prepAsync = ref.watch(spellPreparationProvider(widget.characterId));
    final pending = detail.value?.spellPreparationPending ?? false;
    final reason = detail.value?.spellPreparationReason;

    return PopScope(
      canPop: !pending || (!busy && prepAsync.hasError),
      child: Scaffold(
        key: const Key('prepare-spells'),
        appBar: AppBar(title: Text(l.prepareSpellsTitle), automaticallyImplyLeading: !pending),
        body: prepAsync.when(
          skipLoadingOnReload: true,
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (error, _) => Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(describeCharacterError(error), textAlign: TextAlign.center),
                  const SizedBox(height: 12),
                  FilledButton.icon(
                    onPressed: () => ref.invalidate(spellPreparationProvider(widget.characterId)),
                    icon: const Icon(Icons.refresh),
                    label: Text(l.prepareSpellsRetry),
                  ),
                ],
              ),
            ),
          ),
          data: (prep) {
            init(prep);
            return _buildBody(context, prep, reason ?? prep.reason);
          },
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context, SpellPreparation prep, SpellPreparationReason? reason) {
    final l = context.l5e;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isValid = valid(prep);
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              if (reason != null)
                Text(
                  reason.labelOf(l),
                  key: const Key('prepare-reason'),
                  style: theme.textTheme.titleMedium,
                ),
              if (prep.classes.isEmpty)
                Padding(padding: const EdgeInsets.only(top: 12), child: Text(l.prepareSpellsNone)),
              for (final c in prep.classes)
                PrepareClassSection(
                  key: ValueKey('prepare-class-${c.classIndex}'),
                  prepClass: c,
                  selected: selected![c.classIndex]!,
                  onToggle: (index, on) => setState(() {
                    final set = selected![c.classIndex]!;
                    on ? set.add(index) : set.remove(index);
                  }),
                ),
            ],
          ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (error != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      error!,
                      key: const Key('prepare-error'),
                      style: TextStyle(color: scheme.error),
                    ),
                  ),
                if (!prep.canKeep && prep.keepProblem != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      prep.keepProblem!,
                      key: const Key('prepare-keep-problem'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                OfflineAware(
                  builder: (context, canWrite) => Row(
                    children: [
                      if (prep.canKeep) ...[
                        Expanded(
                          child: OutlinedButton(
                            key: const Key('prepare-keep'),
                            onPressed: canWrite && !busy
                                ? () => run(controller.keepSpellPreparation)
                                : null,
                            child: Text(l.prepareSpellsKeep),
                          ),
                        ),
                        const SizedBox(width: 12),
                      ],
                      Expanded(
                        child: FilledButton(
                          key: const Key('prepare-confirm'),
                          onPressed: canWrite && !busy && isValid ? () => confirm(prep) : null,
                          child: busy
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(l.prepareSpellsConfirm),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
