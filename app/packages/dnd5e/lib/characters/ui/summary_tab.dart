import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/ui/stat_tiles.dart';
import 'package:opentrpg_core/core/theme/components.dart' show SectionHeader;

import '../../catalog/data/models.dart' show ItemModifier;
import '../../catalog/domain/item_modifier_format.dart';
import '../../catalog/ui/detail_widgets.dart';
import '../../l10n/dnd5e_l10n.dart';
import '../character_header.dart' show sizeSourceLabel;
import '../domain/character_format.dart';
import '../domain/height_weight.dart' show formatHeightAndWeight;
import '../models.dart';
import 'ability_card.dart';
import 'breath_weapon_card.dart';
import 'class_save_dc_row.dart';
import 'combat/companion_section.dart';
import 'entity/entity_section.dart';
import 'invalid_choices_notice.dart';
import 'item_enhancements_section.dart';
import 'saving_throw_row.dart';
import 'sheet_tab_support.dart';
import 'summary_combat_grid.dart';
import 'summary_defenses.dart';
import 'summary_senses.dart';

class SummaryTab extends StatelessWidget {
  const SummaryTab({super.key, required this.character, this.canEdit = false, this.isDm = false});

  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;

  @override
  Widget build(BuildContext context) {
    final l = context.l5e;
    final c = character;
    final sheet = c.sheet;
    return SheetTabList(
      children: [
        if (c.invalidChoices.isNotEmpty) InvalidChoicesNotice(character: c),
        SectionHeader.flush(l.sheetSummaryAbilities),
        StatTileGrid(
          key: const Key('abilities-grid'),
          children: [for (final key in abilityKeys) AbilityCard(character: c, abilityKey: key)],
        ),
        SectionHeader.flush(l.sheetSummaryCombat),
        SummaryCombatGrid(character: c),
        FactRow(
          l.sheetSummaryHeightWeight,
          formatHeightAndWeight(c.heightInches, c.weightPounds),
          key: const Key('summary-height-weight'),
        ),
        if (sheet.size.isNotEmpty)
          FactRow(
            l.sheetSummarySize,
            [
              sizeLabel(sheet.size),
              if (sheet.sizeSource case final source?) sizeSourceLabel(c, source),
            ].join(' · '),
            key: const Key('summary-size'),
          ),
        if (sheet.classSaveDcs.isNotEmpty) ...[
          SectionHeader.flush(l.sheetSummaryClassDc),
          for (final dc in sheet.classSaveDcs) ClassSaveDcRow(character: c, dc: dc),
        ],
        if (c.companion != null || c.companionFeature != null) ...[
          SectionHeader.flush(l.sheetSummaryCompanion),
          CompanionSection(character: c, canEdit: canEdit, isDm: isDm),
        ],
        if (EntitySection.shows(c) || canEdit)
          EntitySectionBlock(
            character: c,
            canEdit: canEdit,
            isDm: isDm,
            title: l.entitySectionTitle,
          ),
        SectionHeader.flush(l.sheetSummarySaves),
        for (final key in abilityKeys) SavingThrowRow(character: c, abilityKey: key),
        if (hasDefenses(sheet)) DefensesSection(sheet: sheet),
        if (hasSenses(sheet)) SummarySenses(sheet: sheet),
        if (ItemEnhancementsSection.shows(c))
          ItemEnhancementsSection(character: c, canEdit: canEdit),
        if (sheet.breathWeapon != null) BreathWeaponCard(character: c),
        if (sheet.itemEffects.isNotEmpty) ...[
          SectionHeader.flush(l.sheetSummaryItemEffects),
          for (var i = 0; i < sheet.itemEffects.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '${sheet.itemEffects[i].itemName}: ${describeItemModifier(l, ItemModifier(kind: sheet.itemEffects[i].kind, target: sheet.itemEffects[i].target, value: sheet.itemEffects[i].value))}',
                key: Key('item-effect-$i'),
              ),
            ),
        ],
      ],
    );
  }
}
