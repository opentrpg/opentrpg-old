import 'package:material_ui/material_ui.dart';

import '../../../core/characters/models.dart';
import '../../../core/theme/components.dart';
import '../../../l10n/core_l10n.dart';
import 'character_card.dart';

class CharactersTabList extends StatelessWidget {
  const CharactersTabList({
    super.key,
    required this.characters,
    required this.myUserId,
    required this.isDm,
  });

  final List<CharacterSummary> characters;
  final String myUserId;
  final bool isDm;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return ListView(
      padding: const EdgeInsets.only(top: 8, bottom: 96),
      children: isDm ? _dmChildren(l10n) : _playerChildren(l10n),
    );
  }

  List<Widget> _dmChildren(CoreLocalizations l10n) {
    final players = [
      for (final c in characters)
        if (c.ownerUserId != null) c,
    ];
    final npcs = [
      for (final c in characters)
        if (c.ownerUserId == null) c,
    ];
    return [
      for (final c in players) CharacterCard(character: c),
      if (npcs.isNotEmpty) ...[
        SectionHeader(l10n.charactersTabNpcs, key: const Key('characters-npcs')),
        for (final c in npcs) CharacterCard(character: c),
      ],
    ];
  }

  List<Widget> _playerChildren(CoreLocalizations l10n) {
    final mine = [
      for (final c in characters)
        if (c.ownerUserId == myUserId) c,
    ];
    final party = [
      for (final c in characters)
        if (c.ownerUserId != myUserId && c.ownerUserId != null) c,
    ];
    return [
      if (mine.isNotEmpty) ...[
        SectionHeader(l10n.charactersTabMine, key: const Key('characters-mine')),
        for (final c in mine) CharacterCard(character: c),
      ],
      if (party.isNotEmpty) ...[
        SectionHeader(l10n.charactersTabParty, key: const Key('characters-party')),
        for (final c in party) CharacterCard(character: c, canOpen: false),
      ],
    ];
  }
}
