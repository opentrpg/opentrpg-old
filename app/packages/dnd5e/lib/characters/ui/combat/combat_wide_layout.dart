import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/motion/vignette.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart' show sheetListBottomPadding;

import '../../../l10n/dnd5e_l10n.dart';
import '../../../session/level_up_card.dart';
import '../../models.dart';
import 'combat_rows.dart';
import 'combat_section_bar.dart';
import 'combat_section_children.dart';
import 'combat_view.dart';
import 'combat_view_selection.dart';
import 'vitals_section.dart';

mixin CombatWideLayout on ConsumerState<CombatView>, CombatViewSelection, CombatSectionChildren {
  Widget wideLayout(BuildContext context) {
    final c = widget.character;
    final theme = Theme.of(context);
    final sections = combatSectionsOf(c);
    final wanted = selectedSection ??= storedSection();
    final section = sections.contains(wanted) ? wanted! : sections.first;
    final top = widget.scrollingHeader;
    final bottom = widget.inSession
        ? 96 + MediaQuery.paddingOf(context).bottom
        : sheetListBottomPadding(context);
    final side = DecoratedBox(
      key: const Key('combat-side'),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        border: Border(right: BorderSide(color: context.tokens.rune)),
      ),
      child: ListView(
        padding: EdgeInsets.fromLTRB(16, 8, 16, bottom),
        children: [
          DecoratedBox(
            key: const Key('combat-status'),
            decoration: const BoxDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HpStrip(character: c, canEdit: widget.canEdit, solid: true),
                DeathSaveBanner(character: c),
              ],
            ),
          ),
          CombatGroup(
            key: const Key('combat-conditions'),
            title: context.l5e.combatViewConditions,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: ConditionsPanel(character: c, canEdit: widget.canEdit),
              ),
            ],
          ),
        ],
      ),
    );
    final children = [
      if (widget.inSession && c.pendingLevelUpTo != null) LevelUpCard(character: c),
      ...sectionChildren(section, wide: true),
    ];
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (top is PreferredSizeWidget)
          SizedBox(height: top.preferredSize.height + MediaQuery.paddingOf(context).top, child: top)
        else
          ?top,
        Expanded(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(width: sideColumnWidth, child: side),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    CombatSectionBar(
                      sections: sections,
                      selected: section,
                      onSelected: selectSection,
                    ),
                    Expanded(
                      child: ListView(
                        key: Key('combat-section-${section.name}'),
                        padding: EdgeInsets.fromLTRB(16, 0, 16, bottom),
                        children: children,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
    final keyed = KeyedSubtree(
      key: Key(widget.inSession ? 'player-combat' : 'combat-view'),
      child: body,
    );
    return widget.inSession ? keyed : DarkVignette(active: c.hitPointsCurrent == 0, child: keyed);
  }
}
