import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../catalog/data/models.dart' show titleFromIndex;
import '../catalog/ui/detail_widgets.dart' show FactRow;
import '../i18n/glossary.dart';
import '../l10n/dnd5e_l10n.dart';
import 'character_personality.dart';
import 'domain/character_format.dart';
import 'domain/class_theme.dart';
import 'models.dart';
import 'ui/character_tabs.dart' show titleFromSpellIndex;

String? raceLabelOf(CharacterDetail character, {bool subrace = true}) {
  if (character.raceName == null && character.raceIndex == null) return null;
  final race = localizedTerm(
    GlossaryGroup.races,
    character.raceName ?? titleFromIndex(character.raceIndex!),
    index: character.raceIndex,
    capitalize: true,
  );
  if (!subrace || (character.subraceName == null && character.subraceIndex == null)) return race;
  final sub = localizedTerm(
    GlossaryGroup.subraces,
    character.subraceName ?? titleFromIndex(character.subraceIndex!),
    index: character.subraceIndex,
    capitalize: true,
  );
  return '$race ($sub)';
}

String sizeSourceLabel(CharacterDetail character, String source) {
  if (source == character.raceName) return raceLabelOf(character, subrace: false) ?? source;
  if (source == character.subraceName) {
    return localizedTerm(GlossaryGroup.subraces, source, index: character.subraceIndex, capitalize: true);
  }
  return source;
}

class Dnd5eCharacterHeadline extends ConsumerWidget {
  const Dnd5eCharacterHeadline({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = character;
    final classes = c.classes.isEmpty ? l.characterHeaderNoClass : localizedClassesLabel(c.classes);
    final text = Text(
      [
        raceLabelOf(c) ?? l.characterHeaderNoRace,
        classes,
        if (c.classes.isNotEmpty) l.characterHeaderLevel(c.totalLevel),
      ].join(' · '),
      key: const Key('character-subtitle'),
      style: Theme.of(context).textTheme.bodyMedium,
    );
    final main = mainClassIndex(c);
    if (main == null) return text;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(
          classThemeOf(main).icon,
          key: const Key('character-class-icon'),
          size: 18,
          color: classAccent(context, ref, main),
          semanticLabel: classThemeOf(main).labelOf(l),
        ),
        const SizedBox(width: 6),
        Flexible(child: text),
      ],
    );
  }
}

class Dnd5eCompactHeadline extends ConsumerWidget {
  const Dnd5eCompactHeadline({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final c = character;
    final main = mainClassIndex(c);
    return Row(
      children: [
        AppIcon(classThemeOf(main).icon, size: 18, color: classAccent(context, ref, main)),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            [localizedClassesLabel(c.classes), ?raceLabelOf(c, subrace: false)].join(' · '),
            key: const Key('character-compact-subtitle'),
            style: theme.textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

class CatalogMissingBadge extends StatelessWidget {
  const CatalogMissingBadge({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final scheme = Theme.of(context).colorScheme;
    final missing = character.missingContent.map((m) => m.labelOf(l)).join(', ');
    return Tooltip(
      message: l.characterHeaderMissingTooltip(missing),
      triggerMode: TooltipTriggerMode.tap,
      child: Chip(
        key: const Key('catalog-missing'),
        avatar: Icon(Icons.warning_amber_rounded, size: 16, color: scheme.onErrorContainer),
        label: Text(
          l.characterHeaderMissingBadge,
          style: TextStyle(color: scheme.onErrorContainer),
        ),
        backgroundColor: scheme.errorContainer,
        side: BorderSide.none,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

class Dnd5eNotesFacts extends StatelessWidget {
  const Dnd5eNotesFacts({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final c = character;
    final background = c.backgroundName == null && c.backgroundIndex == null
        ? null
        : localizedTerm(
            GlossaryGroup.backgrounds,
            c.backgroundName ?? titleFromSpellIndex(c.backgroundIndex!),
            index: c.backgroundIndex,
            capitalize: true,
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FactRow(l.characterHeaderBackground, background),
        FactRow(
          l.characterHeaderAlignment,
          c.alignment == null ? null : alignmentLabel(l, c.alignment!),
        ),
        Dnd5ePersonalitySection(character: c),
      ],
    );
  }
}
