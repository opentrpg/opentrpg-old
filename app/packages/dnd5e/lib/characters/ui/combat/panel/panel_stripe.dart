import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/theme/reserved_gold.dart';
import 'package:opentrpg_core/core/theme/styled_card.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

enum StripeTone { active, magic }

class PanelStripe extends StatelessWidget {
  const PanelStripe({super.key, required this.tone, required this.child});

  final StripeTone tone;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final active = tone == StripeTone.active;
    final card = StyledCard(
      stripe: active ? tokens.oldGold : tokens.arcane,
      margin: EdgeInsets.zero,
      padding: const EdgeInsetsDirectional.only(start: 8),
      child: child,
    );
    return active ? ReservedGold(reason: GoldReason.active, child: card) : card;
  }
}
