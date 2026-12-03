import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../data/models.dart';

const pinSize = 40.0;

class PinGlyph extends StatelessWidget {
  const PinGlyph({super.key, required this.pin, required this.showHidden, required this.lifted});

  final MapPin pin;
  final bool showHidden;
  final bool lifted;

  @override
  Widget build(BuildContext context) {
    final color = parsePinColor(pin.color) ?? Theme.of(context).colorScheme.primary;
    return Tooltip(
      message: pin.title,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Icon(
            pin.icon.icon,
            size: lifted ? 40 : 36,
            color: color,
            shadows: const [Shadow(blurRadius: 4, color: Colors.black54)],
          ),
          if (showHidden)
            const Positioned(
              right: 2,
              top: 0,
              child: Icon(
                Icons.visibility_off,
                size: 14,
                color: Colors.white,
                shadows: [Shadow(blurRadius: 3, color: Colors.black)],
              ),
            ),
        ],
      ),
    );
  }
}

class PinLabel extends StatelessWidget {
  const PinLabel({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 160),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: tokens.stoneRaised.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(color: tokens.rune),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          child: Text(
            text,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(color: tokens.bone),
          ),
        ),
      ),
    );
  }
}
