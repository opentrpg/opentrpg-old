import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../l10n/dnd5e_l10n.dart';
import 'models.dart';

class Dnd5ePersonalitySection extends StatelessWidget {
  const Dnd5ePersonalitySection({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final c = character;
    final l10n = context.l5e;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SectionHeader.flush(l10n.notesTabPersonality),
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
