import 'package:flutter/widgets.dart';

import '../characters/models.dart' show RestKind;
import 'rest_animations.dart';

void showRestCelebration(BuildContext context, RestKind kind) {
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

  final RestKind kind;
  final VoidCallback? onDone;

  @override
  Widget build(BuildContext context) {
    const area = SizedBox.expand();
    return IgnorePointer(
      child: switch (kind) {
        RestKind.short => CampfireBurst(
          key: const Key('rest-celebration-short'),
          playOnMount: true,
          onCompleted: onDone,
          child: area,
        ),
        RestKind.long => MoonPass(
          key: const Key('rest-celebration-long'),
          playOnMount: true,
          onCompleted: onDone,
          child: area,
        ),
      },
    );
  }
}
