import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/icon_label.dart';

import '../../../l10n/dnd5e_l10n.dart';
import 'combat_section.dart';
import 'combat_view.dart';


class CombatSectionBar extends StatefulWidget {
  const CombatSectionBar({
    super.key,
    required this.sections,
    required this.selected,
    required this.onSelected,
  });

  final List<CombatSection> sections;
  final CombatSection selected;
  final ValueChanged<CombatSection> onSelected;

  @override
  State<CombatSectionBar> createState() => _SectionBarState();
}

class _SectionBarState extends State<CombatSectionBar> with TickerProviderStateMixin {
  late TabController _controller = _create();

  TabController _create() => TabController(
    length: widget.sections.length,
    initialIndex: widget.sections.indexOf(widget.selected).clamp(0, widget.sections.length - 1),
    vsync: this,
  );

  @override
  void didUpdateWidget(CombatSectionBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sections.length != widget.sections.length) {
      _controller.dispose();
      _controller = _create();
      return;
    }
    final index = widget.sections.indexOf(widget.selected);
    if (index >= 0 && index != _controller.index) _controller.index = index;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Theme.of(context).scaffoldBackgroundColor,
      child: SizedBox(
        height: sectionBarHeight,
        child: TabBar(
          key: const Key('combat-tabs'),
          controller: _controller,
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          indicatorSize: TabBarIndicatorSize.tab,
          onTap: (index) => widget.onSelected(widget.sections[index]),
          tabs: [
            for (final section in widget.sections)
              IconTab(
                key: Key('combat-tab-${section.name}'),
                height: sectionBarHeight,
                icon: section.icon,
                text: section.labelOf(context.l5e),
              ),
          ],
        ),
      ),
    );
  }
}
