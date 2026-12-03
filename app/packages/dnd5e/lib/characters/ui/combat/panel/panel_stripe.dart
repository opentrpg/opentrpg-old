import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/stripe.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

enum StripeTone { active, magic }

class PanelStripe extends StatelessWidget {
  const PanelStripe({super.key, required this.tone, required this.child});

  final StripeTone tone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final block = DecoratedBox(
      decoration: ShapeDecoration(
        shape: StripeBorder(
          stripe: tone == StripeTone.active ? tokens.oldGold : tokens.arcane,
          borderRadius: const BorderRadius.all(Radius.circular(8)),
        ),
      ),
      child: Padding(padding: const EdgeInsets.only(left: 12), child: child),
    );
    return tone == StripeTone.active
        ? ReservedGold(reason: GoldReason.active, child: block)
        : block;
  }
}
