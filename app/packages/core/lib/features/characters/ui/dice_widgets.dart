import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_icon.dart';
import '../../../core/theme/icons.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/ui/detail_widgets.dart' show diceDockHeight;
import '../../../l10n/core_l10n.dart';

class DiceDock extends StatelessWidget {
  const DiceDock({super.key = const Key('dice-dock'), required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: tokens.rune.withValues(alpha: 0.8))),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: diceDockHeight,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [child]),
          ),
        ),
      ),
    );
  }
}

class DiceFab extends StatelessWidget {
  const DiceFab({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      key: const Key('dice-fab'),
      tooltip: context.l10n.characterDiceTooltip,
      onPressed: onPressed,
      elevation: 0,
      focusElevation: 0,
      hoverElevation: 0,
      highlightElevation: 0,
      child: const AppIcon(AppIcons.dice, size: 30),
    );
  }
}
