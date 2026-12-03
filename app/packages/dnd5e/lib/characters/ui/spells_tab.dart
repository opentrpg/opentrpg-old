import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../dnd5e_characters_controller.dart' show spellInfoKey, spellInfoProvider;
import '../../catalog/domain/catalog_format.dart';
import '../../catalog/ui/detail_widgets.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../models.dart';
import 'sheet_spell_tile.dart';
import 'sheet_tab_support.dart';
import 'spellcasting_row.dart';

class SpellsTab extends ConsumerWidget {
  const SpellsTab({super.key, required this.character});

  final CharacterDetail character;

  String _grantedDetail(Dnd5eLocalizations l, String entry, CharacterSpell spell, int level) {
    final label = level < 0 ? l.sheetSpellsSpell : spellLevelLabel(l, level);
    final uses = character.resources
        .where((r) => r.key == '$entry.${spell.spellIndex}')
        .firstOrNull;
    if (uses == null) return label;
    final left = (uses.max - uses.used).clamp(0, uses.max);
    return '$label · ${l.sheetSpellsUses(left, uses.max)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l5e;
    final c = character;
    final info = ref
        .watch(spellInfoProvider(spellInfoKey(c.spells.map((s) => s.spellIndex))))
        .value;
    final theme = Theme.of(context);

    int levelOf(CharacterSpell s) => s.level ?? info?[s.spellIndex]?.level ?? -1;
    String nameOf(CharacterSpell s) =>
        s.name ?? info?[s.spellIndex]?.name ?? titleFromSpellIndex(s.spellIndex);
    int byLevelThenName(CharacterSpell a, CharacterSpell b) {
      final byLevel = levelOf(a).compareTo(levelOf(b));
      return byLevel != 0 ? byLevel : nameOf(a).compareTo(nameOf(b));
    }

    Widget tile(Key key, String entry, CharacterSpell s, {String? detail, String? chip}) =>
        sheetSpellTile(
          context,
          key: key,
          spellIndex: s.spellIndex,
          name: nameOf(s),
          category: s.category ?? info?[s.spellIndex]?.category,
          castingTime: info?[s.spellIndex]?.castingTime,
          detail: detail ?? _grantedDetail(l, entry, s, levelOf(s)),
          chip: chip,
        );

    final raceCasting = c.sheet.spellcasting
        .where((s) => s.classIndex == raceSpellClassIndex)
        .firstOrNull;
    final raceSpells = c.spells.where((s) => s.classIndex == raceSpellClassIndex).toList()
      ..sort(byLevelThenName);
    final granted = [
      for (final sc in c.sheet.spellcasting)
        if (sc.name != null && sc.classIndex != raceSpellClassIndex) sc,
    ];
    final grantedIndexes = {for (final g in granted) g.classIndex};
    List<CharacterSpell> spellsOf(String classIndex) =>
        c.spells.where((s) => s.classIndex == classIndex).toList()..sort(byLevelThenName);

    final byLevel = <int, List<CharacterSpell>>{};
    for (final s in c.spells.where(
      (s) => s.classIndex != raceSpellClassIndex && !grantedIndexes.contains(s.classIndex),
    )) {
      byLevel.putIfAbsent(levelOf(s), () => []).add(s);
    }
    final levels = byLevel.keys.toList()..sort((a, b) => a == -1 ? 1 : (b == -1 ? -1 : a - b));
    final slots = c.spellSlots.where((s) => s.max > 0).toList()
      ..sort((a, b) => a.level.compareTo(b.level));
    final concentrating = c.concentratingOnSpellIndex;

    return SheetTabList(
      children: [
        for (final sc in c.sheet.spellcasting)
          if (sc.classIndex != raceSpellClassIndex && !grantedIndexes.contains(sc.classIndex))
            SpellcastingRow(character: c, spellcasting: sc),
        if (concentrating != null)
          FactRow(
            l.sheetSpellsConcentration,
            info?[concentrating]?.name ?? titleFromSpellIndex(concentrating),
          ),
        if (slots.isNotEmpty) ...[
          SectionHeader.flush(l.sheetSpellsSlots),
          for (final slot in slots)
            ListTile(
              key: Key('slot-${slot.level}'),
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: Text(slot.level == 0 ? l.sheetSpellsPact : l.sheetSpellsSlotLevel(slot.level)),
              trailing: Text(l.sheetSpellsSlotUsed(slot.used, slot.max)),
            ),
        ],
        if (c.spells.isEmpty) ...[
          SectionHeader.flush(l.sheetSpellsTitle),
          Text(l.sheetSpellsNone, style: theme.textTheme.bodyMedium),
        ],
        if (raceCasting != null || raceSpells.isNotEmpty)
          Column(
            key: const Key('spells-race'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader.flush(l.sheetSpellsRace),
              if (raceCasting != null) SpellcastingRow(character: c, spellcasting: raceCasting),
              for (final s in raceSpells)
                tile(
                  Key('spell-race-${s.spellIndex}'),
                  raceSpellClassIndex,
                  s,
                  chip: l.sheetSpellsAlwaysPrepared,
                ),
            ],
          ),
        for (final g in granted)
          Column(
            key: Key('spells-granted-${g.classIndex}'),
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionHeader.flush(g.name!),
              SpellcastingRow(character: c, spellcasting: g),
              for (final s in spellsOf(g.classIndex))
                tile(
                  Key('spell-${g.classIndex}-${s.spellIndex}'),
                  g.classIndex,
                  s,
                  chip: s.alwaysPrepared ? l.sheetSpellsAlwaysPrepared : null,
                ),
            ],
          ),
        for (final level in levels) ...[
          SectionHeader.flush(level < 0 ? l.sheetSpellsOther : spellLevelLabel(l, level)),
          for (final s in byLevel[level]!)
            tile(
              Key('spell-${s.spellIndex}'),
              s.classIndex,
              s,
              detail: spellSourceLabel(l, c, s.classIndex),
              chip: s.alwaysPrepared
                  ? l.sheetSpellsAlwaysPrepared
                  : s.isPrepared
                  ? l.sheetSpellsPrepared
                  : null,
            ),
        ],
      ],
    );
  }
}
