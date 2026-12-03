import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/motion/vignette.dart';
import 'package:opentrpg_core/core/ui/detail_widgets.dart' show sheetListBottomPadding;
import 'package:opentrpg_core/core/ui/short_screen.dart';

import '../../../session/level_up_card.dart';
import '../../models.dart';
import 'combat_headers.dart';
import 'combat_section_bar.dart';
import 'combat_section_children.dart';
import 'combat_view.dart';
import 'combat_view_selection.dart';
import 'vitals_section.dart';

mixin CombatNarrowLayout
    on ConsumerState<CombatView>, CombatViewSelection, CombatSectionChildren, TickerProvider {
  Widget narrowLayout(BuildContext context) {
    final c = widget.character;
    final sections = combatSectionsOf(c);
    final wanted = selectedSection ??= storedSection();
    final section = sections.contains(wanted) ? wanted! : sections.first;
    final status = CombatStatusHeader(
      character: c,
      canEdit: widget.canEdit,
      onShowStates: () => selectSection(CombatSection.status),
    );
    final header = switch (widget.scrollingHeader) {
      null => status,
      final PreferredSizeWidget top => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            height: top.preferredSize.height + MediaQuery.paddingOf(context).top,
            child: top,
          ),
          status,
        ],
      ),
      final top => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [top, status],
      ),
    };
    final bar = CombatSectionBar(sections: sections, selected: section, onSelected: selectSection);
    final padding = EdgeInsets.fromLTRB(
      16,
      0,
      16,
      widget.inSession
          ? 96 + MediaQuery.paddingOf(context).bottom
          : sheetListBottomPadding(context),
    );
    final children = [
      if (widget.inSession && c.pendingLevelUpTo != null) LevelUpCard(character: c),
      ...sectionChildren(section),
    ];
    final sectionKey = Key('combat-section-${section.name}');
    final Widget body;
    if (isShortScreen(context)) {
      body = CustomScrollView(
        key: sectionKey,
        slivers: [
          SliverPersistentHeader(
            floating: true,
            delegate: FixedExtentHeader(
              extent: headerHeight,
              child: MeasuredBox(onSize: headerMeasured, child: header),
              vsync: this,
              snapConfiguration: snap,
            ),
          ),
          SliverPersistentHeader(
            pinned: true,
            delegate: FixedExtentHeader(extent: sectionBarHeight, child: bar),
          ),
          SliverPadding(
            padding: padding,
            sliver: SliverList.list(children: children),
          ),
        ],
      );
    } else {
      body = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          header,
          bar,
          Expanded(
            child: ListView(key: sectionKey, padding: padding, children: children),
          ),
        ],
      );
    }
    final keyed = KeyedSubtree(
      key: Key(widget.inSession ? 'player-combat' : 'combat-view'),
      child: body,
    );
    return widget.inSession ? keyed : DarkVignette(active: c.hitPointsCurrent == 0, child: keyed);
  }
}
