import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/components.dart' show SectionHeader;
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
        SectionHeader.flush(l10n.notesTabNotes),
        c.notes.trim().isEmpty ? Text(l10n.notesTabNoNotes) : SelectableText(c.notes),
        SectionHeader.flush(l10n.notesTabBackstory),
        c.backstory.trim().isEmpty ? Text(l10n.notesTabNoBackstory) : SelectableText(c.backstory),
      ],
    );
  }
}
