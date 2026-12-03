import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/characters/models.dart';
import '../../../core/systems/system_registry.dart';
import '../../../core/ui/detail_widgets.dart';
import '../../../l10n/core_l10n.dart';

class NotesTab extends ConsumerWidget {
  const NotesTab({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = character;
    final l10n = context.l10n;
    final facts = ref.watch(campaignSystemUiProvider(c.campaignId)).notesFacts(c);
    return ListView(
      key: const Key('sheet-tab-list'),
      padding: EdgeInsets.fromLTRB(16, 8, 16, sheetListBottomPadding(context)),
      children: [
        ?facts,
        SectionTitle(l10n.notesTabPersonality),
        if (!c.hasPersonality)
          Text(l10n.notesTabNoPersonality, key: const Key('sheet-personality-empty'))
        else
          Column(
            key: const Key('sheet-personality'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _PersonalityRow(l10n.notesTabTraits, c.personalityTraits),
              _PersonalityRow(l10n.notesTabIdeal, c.ideals),
              _PersonalityRow(l10n.notesTabBond, c.bonds),
              _PersonalityRow(l10n.notesTabFlaw, c.flaws),
              _PersonalityRow(l10n.notesTabBackgroundDetail, c.backgroundDetail),
            ],
          ),
        SectionTitle(l10n.notesTabNotes),
        c.notes.trim().isEmpty ? Text(l10n.notesTabNoNotes) : SelectableText(c.notes),
        SectionTitle(l10n.notesTabBackstory),
        c.backstory.trim().isEmpty ? Text(l10n.notesTabNoBackstory) : SelectableText(c.backstory),
      ],
    );
  }
}

class _PersonalityRow extends StatelessWidget {
  const _PersonalityRow(this.label, this.text);

  final String label;
  final String text;

  @override
  Widget build(BuildContext context) {
    if (text.trim().isEmpty) return const SizedBox.shrink();
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: theme.textTheme.labelMedium),
          SelectableText(text.trim()),
        ],
      ),
    );
  }
}
