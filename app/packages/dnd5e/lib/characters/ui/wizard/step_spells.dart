import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../catalog/ui/catalog_detail_links.dart';
import '../../../ui/spell_category.dart';
import '../../../l10n/dnd5e_l10n.dart';
import '../../data/character_wizard_controller.dart';
import '../../models.dart';
import '../spell_picker_page.dart';
import 'step_basics.dart' show stepPadding;

class SpellsStep extends ConsumerWidget {
  const SpellsStep({super.key, required this.args});

  final WizardArgs args;

  Future<void> _pick(
    BuildContext context,
    WidgetRef ref,
    WizardState state, {
    required bool cantrips,
  }) async {
    final detail = state.classDetail!;
    final remaining = cantrips
        ? state.maxCantrips - state.cantrips.length
        : state.maxSpells - state.leveledSpells.length;
    final picked = await Navigator.of(context).push<List<CharacterSpell>>(
      MaterialPageRoute(
        builder: (_) => SpellPickerPage(
          classes: [(classIndex: detail.index, className: detail.name, level: 1)],
          chosen: {for (final s in state.spells) s.spellIndex},
          minLevel: cantrips ? 0 : 1,
          maxLevel: cantrips ? 0 : null,
          limit: remaining < 0 ? 0 : remaining,
          title: _pickLabel(context.l5e, state, cantrips),
          campaignId: args.campaignId,
        ),
      ),
    );
    if (picked == null || picked.isEmpty) return;
    ref.read(characterWizardControllerProvider(args).notifier).addSpells(picked);
  }

  String _pickLabel(Dnd5eLocalizations l, WizardState state, bool cantrips) => cantrips
      ? l.wizardSpellsPickCantrips
      : state.hasSpellbook
      ? l.wizardSpellsPickBook
      : l.wizardSpellsPick;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final state = ref.watch(characterWizardControllerProvider(args));
    final controller = ref.read(characterWizardControllerProvider(args).notifier);
    final theme = Theme.of(context);

    Widget section({
      required String title,
      required int max,
      required List<CharacterSpell> chosen,
      required bool cantrips,
      String? hint,
    }) {
      final over = chosen.length > max;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.wizardSpellsCounter(title, chosen.length, max),
            key: Key(cantrips ? 'wizard-cantrips-counter' : 'wizard-spells-counter'),
            style: theme.textTheme.titleMedium?.copyWith(
              color: over ? theme.colorScheme.error : null,
            ),
          ),
          if (hint != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(hint, style: theme.textTheme.bodySmall),
            ),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final s in chosen)
                InputChip(
                  key: Key('spell-${s.spellIndex}'),
                  avatar: SpellCategoryIcon(s.category, size: 16),
                  label: Text(s.name ?? s.spellIndex),
                  tooltip: l.wizardSpellsDetail,
                  onPressed: () => openSpellDetail(context, s.spellIndex),
                  onDeleted: () => controller.removeSpell(s.spellIndex),
                ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(
              key: Key(cantrips ? 'wizard-pick-cantrips' : 'wizard-pick-spells'),
              onPressed: chosen.length >= max
                  ? null
                  : () => _pick(context, ref, state, cantrips: cantrips),
              icon: const Icon(Icons.add),
              label: Text(_pickLabel(l, state, cantrips)),
            ),
          ),
        ],
      );
    }

    return ListView(
      key: const Key('step-spells'),
      padding: stepPadding,
      children: [
        if (state.maxCantrips > 0)
          section(
            title: l.wizardSpellsCantrips,
            max: state.maxCantrips,
            chosen: state.cantrips,
            cantrips: true,
          ),
        if (state.maxSpells > 0) ...[
          const SizedBox(height: 16),
          section(
            title: state.hasSpellbook ? l.wizardSpellsBook : l.wizardSpellsSpells,
            max: state.maxSpells,
            chosen: state.leveledSpells,
            cantrips: false,
            hint: state.hasSpellbook ? l.wizardSpellsBookHint : null,
          ),
        ],
        if (state.hasSpellbook) ...[
          const SizedBox(height: 16),
          Text(
            l.wizardSpellsPrepared(state.preparedChosen.length, state.maxPrepared),
            key: const Key('wizard-prepared-counter'),
            style: theme.textTheme.titleMedium?.copyWith(
              color: state.preparedChosen.length > state.maxPrepared
                  ? theme.colorScheme.error
                  : null,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(l.wizardSpellsPreparedHint, style: theme.textTheme.bodySmall),
          ),
          if (state.leveledSpells.isEmpty)
            Text(l.wizardSpellsPickFirst, style: theme.textTheme.bodySmall),
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final s in state.leveledSpells)
                FilterChip(
                  key: Key('prepare-${s.spellIndex}'),
                  avatar: SpellCategoryIcon(s.category, size: 16),
                  label: Text(s.name ?? s.spellIndex),
                  selected: state.preparedChosen.contains(s.spellIndex),
                  onSelected: (_) => controller.togglePrepared(s.spellIndex),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
