import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';
import 'character_features.dart';
import 'class_features.dart';
import 'feats_section.dart';
import 'level_up/character_choices_section.dart';
import 'sheet_tab_support.dart';

class TraitsTab extends ConsumerWidget {
  const TraitsTab({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = character;
    if (c.classes.isEmpty && c.raceIndex == null) {
      return SheetTabList(children: [Text(context.l5e.sheetTraitsEmpty)]);
    }
    return SheetTabList(
      children: [
        if (c.choices.isNotEmpty) CharacterChoicesSection(character: c),
        if (c.features.isNotEmpty)
          CharacterFeatures(character: c)
        else
          for (final cls in c.classes) ClassFeatures(characterClass: cls),
        if (c.raceIndex != null) RaceTraits(raceIndex: c.raceIndex!, subraceIndex: c.subraceIndex),
        FeatsSection(character: c),
      ],
    );
  }
}
