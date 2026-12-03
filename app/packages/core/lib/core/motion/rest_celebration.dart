import 'package:flutter/widgets.dart';

import '../systems/rest_option.dart';
import '../theme/icons.dart';
import 'rest_animations.dart';

void showRestCelebration(BuildContext context, RestOption kind) {
  final overlay = Overlay.maybeOf(context, rootOverlay: true);
  if (overlay == null) return;
  late final OverlayEntry entry;
  var removed = false;
  void remove() {
    if (removed) return;
    removed = true;
    entry.remove();
  }

  entry = OverlayEntry(
    builder: (_) => RestCelebration(kind: kind, onDone: remove),
  );
  overlay.insert(entry);
}

class RestCelebration extends StatelessWidget {
  const RestCelebration({super.key, required this.kind, this.onDone});

  final RestOption kind;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    const area = SizedBox.expand();
    return IgnorePointer(
      child: kind.icon == AppIcons.moon
          ? MoonPass(
              key: Key('rest-celebration-${kind.key}'),
              playOnMount: true,
              onCompleted: onDone,
              child: area,
            )
          : CampfireBurst(
              key: Key('rest-celebration-${kind.key}'),
              playOnMount: true,
              onCompleted: onDone,
              child: area,
            ),
    );
  }
}
