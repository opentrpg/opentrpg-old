import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../session/ui/player/combat_items_section.dart';
import '../entity/entity_combat_group.dart';
import '../entity/entity_section.dart';
import 'attacks_section.dart';
import 'class_panels.dart';
import 'combat_view.dart';
import 'companion_section.dart';
import 'resources_section.dart';
import 'rest_section.dart';
import 'spells_section.dart';
import 'status_section.dart';

mixin CombatSectionChildren on ConsumerState<CombatView> {
  List<Widget> sectionChildren(CombatSection section, {bool wide = false}) {
    final c = widget.character;
    final canEdit = widget.canEdit;
    final isDm = widget.isDm;
    return switch (section) {
      CombatSection.actions => [
        ClassPanelGroups(character: c, canEdit: canEdit, isDm: isDm),
        EntityCombatGroup(character: c, canEdit: canEdit),
        AttacksSection(character: c),
        SpellsSection(character: c, canEdit: canEdit),
      ],
      CombatSection.spells => [SpellListSection(character: c, canEdit: canEdit, isDm: isDm)],
      CombatSection.resources => [ResourcesSection(character: c, canEdit: canEdit, isDm: isDm)],
      CombatSection.status => [
        CombatStatusSection(character: c, canEdit: canEdit, isDm: isDm, conditions: !wide),
      ],
      CombatSection.more => [
        CompanionSection(character: c, canEdit: canEdit, isDm: isDm),
        if (EntitySection.shows(c) || canEdit)
          EntitySectionBlock(character: c, canEdit: canEdit, isDm: isDm),
        if (widget.inSession)
          CombatItemsSection(character: c, canEdit: canEdit)
        else
          ConsumablesSection(character: c, canEdit: canEdit),
        if (!widget.inSession) RestSection(character: c, canEdit: canEdit, isDm: isDm),
      ],
    };
  }
}
