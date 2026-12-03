import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/ui/short_screen.dart';

import '../../models.dart';
import 'combat_narrow_layout.dart';
import 'combat_section.dart';
import 'combat_section_children.dart';
import 'combat_support.dart';
import 'combat_view_selection.dart';
import 'combat_wide_layout.dart';

export 'combat_section.dart';

class CombatView extends ConsumerStatefulWidget {
  const CombatView({
    super.key,
    required this.character,
    required this.canEdit,
    this.isDm = false,
    this.inSession = false,
    this.scrollingHeader,
  });

  final CharacterDetail character;
  final bool canEdit;
  final bool isDm;
  final bool inSession;

  final Widget? scrollingHeader;

  @override
  ConsumerState<CombatView> createState() => _CombatViewState();
}

class _CombatViewState extends ConsumerState<CombatView>
    with
        SingleTickerProviderStateMixin,
        CombatViewSelection,
        CombatSectionChildren,
        CombatWideLayout,
        CombatNarrowLayout {
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final wide = constraints.maxWidth >= wideCombatWidth && !isShortScreen(context);
      return CombatWide(wide: wide, child: wide ? wideLayout(context) : narrowLayout(context));
    },
  );
}
