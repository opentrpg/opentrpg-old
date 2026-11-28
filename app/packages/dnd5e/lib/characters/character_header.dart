import 'package:flutter/material.dart';
import 'package:opentrpg_core/core/theme/app_icon.dart';

import '../catalog/data/models.dart' show titleFromIndex;
import '../catalog/ui/detail_widgets.dart' show FactRow;
import '../i18n/glossary.dart';
import 'domain/character_format.dart';
import 'domain/class_theme.dart';
import 'models.dart';
import 'ui/character_tabs.dart' show titleFromSpellIndex;

/// The race of [character] in Spanish (the glossary, ADR 0013; the name the
/// content gives for a race outside it), with the subrace in brackets when
/// [subrace] ("Enano (Enano de las colinas)"); null without a race.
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

/// "Raza (subraza) · Clases · Nivel N" under the name of a character, with the
/// icon of its main class; the classes by their Spanish name
/// ([localizedClassesLabel]). Key: `character-subtitle` (and
/// `character-class-icon`).
class Dnd5eCharacterHeadline extends StatelessWidget {
  const Dnd5eCharacterHeadline({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final c = character;
    final classes = c.classes.isEmpty ? 'Sin clase' : localizedClassesLabel(c.classes);
    final text = Text(
      '${raceLabelOf(c) ?? 'Sin raza'} · $classes'
      '${c.classes.isEmpty ? '' : ' · Nivel ${c.totalLevel}'}',
      key: const Key('character-subtitle'),
      style: Theme.of(context).textTheme.bodyMedium,
    );
    final main = mainClassIndex(c);
    if (main == null) return text;
    // As wide as its text: it shares a row with the buttons of the header.
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AppIcon(
          classThemeOf(main).icon,
          key: const Key('character-class-icon'),
          size: 18,
          color: Theme.of(context).colorScheme.primary,
          semanticLabel: classThemeOf(main).labelEs,
        ),
        const SizedBox(width: 6),
        Flexible(child: text),
      ],
    );
  }
}

/// "Guerrero 3 · Humano" with the icon of the main class: the short line under
/// the name in the app bar of the sheet and in the header of "Mi sesión". The
/// classes and the race carry their Spanish names ([localizedClassesLabel],
/// [raceLabelOf]).
/// Key: `character-compact-subtitle`.
class Dnd5eCompactHeadline extends StatelessWidget {
  const Dnd5eCompactHeadline({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = character;
    return Row(
      children: [
        AppIcon(classThemeOf(mainClassIndex(c)).icon, size: 18, color: theme.colorScheme.primary),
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

/// "Contenido no disponible": part of the character comes from a content pack
/// that was removed. The tooltip names what is missing.
class CatalogMissingBadge extends StatelessWidget {
  const CatalogMissingBadge({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final missing = character.missingContent.join(', ');
    return Tooltip(
      message: 'Falta en el catálogo: $missing. La ficha conserva los datos.',
      triggerMode: TooltipTriggerMode.tap,
      child: Chip(
        key: const Key('catalog-missing'),
        avatar: Icon(Icons.warning_amber_rounded, size: 16, color: scheme.onErrorContainer),
        label: Text('Contenido no disponible', style: TextStyle(color: scheme.onErrorContainer)),
        backgroundColor: scheme.errorContainer,
        side: BorderSide.none,
        visualDensity: VisualDensity.compact,
      ),
    );
  }
}

/// Background and alignment, on top of "Notas".
class Dnd5eNotesFacts extends StatelessWidget {
  const Dnd5eNotesFacts({super.key, required this.character});

  final CharacterDetail character;

  @override
  Widget build(BuildContext context) {
    final c = character;
    final background =
        c.backgroundName ??
        (c.backgroundIndex == null ? null : titleFromSpellIndex(c.backgroundIndex!));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FactRow('Trasfondo', background),
        FactRow('Alineamiento', c.alignment == null ? null : alignmentLabel(c.alignment!)),
      ],
    );
  }
}
