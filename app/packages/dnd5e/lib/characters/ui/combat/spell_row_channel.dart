import 'package:material_ui/material_ui.dart';

import '../../../catalog/data/models.dart' show SpellDetail;
import '../../../l10n/dnd5e_l10n.dart';
import '../../models.dart';

List<String> spellChannelNames(CharacterDetail character, SpellDetail spell) {
  final channel = character.companionFeature?.spellChannel;
  if (channel == null || !channel.allows(spell.range)) return const [];
  final companions = character.companions.isNotEmpty
      ? character.companions
      : [?character.companion];
  return [for (final c in companions) c.name];
}

class SpellChannelToggle extends StatefulWidget {
  const SpellChannelToggle({super.key, required this.spellIndex, required this.names});

  final String spellIndex;
  final List<String> names;

  @override
  State<SpellChannelToggle> createState() => _SpellChannelToggleState();
}

class _SpellChannelToggleState extends State<SpellChannelToggle> {
  int? _through;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 8,
    children: [
      for (final (i, name) in widget.names.indexed)
        FilterChip(
          key: Key('spell-channel-${widget.spellIndex}-$i'),
          label: Text(context.l5e.spellsThroughCompanion(name)),
          selected: _through == i,
          onSelected: (value) => setState(() => _through = value ? i : null),
        ),
    ],
  );
}
