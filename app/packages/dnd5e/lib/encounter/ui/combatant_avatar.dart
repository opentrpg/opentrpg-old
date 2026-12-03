import 'package:material_ui/material_ui.dart';
import 'package:opentrpg_core/core/files/authenticated_image.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';

import '../encounter_models.dart';

Color attitudeColor(BuildContext context, Attitude attitude) {
  final tokens = context.tokens;
  return switch (attitude) {
    Attitude.ally => tokens.moss,
    Attitude.neutral => tokens.boneMuted,
    Attitude.enemy => tokens.blood,
  };
}

Color attitudeTextColor(BuildContext context, Attitude attitude) {
  final tokens = context.tokens;
  return switch (attitude) {
    Attitude.ally => tokens.mossText,
    Attitude.neutral => tokens.boneMuted,
    Attitude.enemy => tokens.bloodText,
  };
}

class CombatantAvatar extends StatelessWidget {
  const CombatantAvatar({super.key, required this.combatant, this.size = 36});

  final Combatant combatant;
  final double size;

  static const ring = 2.0;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final color = attitudeColor(context, combatant.attitude);
    final url = combatant.portraitUrl;
    final inner = size - 2 * ring;
    return Opacity(
      opacity: combatant.isDown ? 0.55 : 1,
      child: Container(
        key: Key('combatant-avatar-${combatant.id}'),
        width: size,
        height: size,
        padding: const EdgeInsets.all(ring),
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
        child: ClipOval(
          child: url == null
              ? ColoredBox(
                  color: tokens.stoneRaised,
                  child: Center(
                    child: Text(
                      combatant.initials,
                      maxLines: 1,
                      style: TextStyle(
                        color: tokens.bone,
                        fontSize: inner * (combatant.initials.length > 1 ? 0.36 : 0.44),
                        fontWeight: FontWeight.w700,
                        height: 1,
                      ),
                    ),
                  ),
                )
              : AuthenticatedImage(url: url, width: inner, height: inner, compact: true),
        ),
      ),
    );
  }
}
