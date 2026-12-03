import 'package:material_ui/material_ui.dart';

import '../../../core/files/authenticated_image.dart';
import '../../../core/theme/tokens.dart';
import '../data/fog.dart';
import '../data/models.dart';
import 'fog_layers.dart';
import 'pin_widgets.dart';

export 'fog_layers.dart';
export 'pin_widgets.dart';

class MapCanvas extends StatelessWidget {
  const MapCanvas({
    super.key,
    required this.map,
    required this.size,
    required this.isDm,
    required this.transform,
    this.fog,
    this.fogOverlay,
    this.fogOpacity = 1,
    this.fogDraft,
    this.draggingId,
    this.dragPosition = Offset.zero,
    this.pinsInteractive = true,
    this.onLongPress,
    this.onTapAt,
    this.onTapPin,
    this.onDragStart,
    this.onDragUpdate,
    this.onDragEnd,
  });

  final MapDetail map;
  final Size size;
  final bool isDm;
  final TransformationController transform;

  final MapFogImage? fog;

  final Widget? fogOverlay;
  final double fogOpacity;
  final Widget? fogDraft;
  final String? draggingId;
  final Offset dragPosition;

  final bool pinsInteractive;

  final void Function(double x, double y)? onLongPress;

  final void Function(double x, double y)? onTapAt;
  final ValueChanged<MapPin>? onTapPin;
  final ValueChanged<MapPin>? onDragStart;
  final ValueChanged<Offset>? onDragUpdate;
  final ValueChanged<MapPin>? onDragEnd;

  Offset _relative(Offset local) =>
      Offset((local.dx / size.width).clamp(0.0, 1.0), (local.dy / size.height).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    final drag = isDm && onDragStart != null;
    return GestureDetector(
      onLongPressStart: isDm && onLongPress != null
          ? (details) {
              final point = _relative(details.localPosition);
              onLongPress!(point.dx, point.dy);
            }
          : null,
      onTapUp: onTapAt == null
          ? null
          : (details) {
              final point = _relative(details.localPosition);
              onTapAt!(point.dx, point.dy);
            },
      child: SizedBox(
        key: const Key('map-canvas'),
        width: size.width,
        height: size.height,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned.fill(
              child: AuthenticatedImage(
                key: const Key('map-image'),
                url: map.url,
                fit: BoxFit.fill,
              ),
            ),
            if (fogOverlay case final overlay?)
              Positioned.fill(child: IgnorePointer(child: overlay))
            else if (fog case final fog?)
              Positioned.fill(
                child: IgnorePointer(
                  child: FogLayer(key: const Key('map-fog'), fog: fog, opacity: fogOpacity),
                ),
              )
            else if (!isDm && map.hasFog)
              Positioned.fill(
                child: ColoredBox(
                  key: const Key('map-fog-pending'),
                  color: context.tokens.obsidian,
                ),
              ),
            if (fogDraft case final draft?) Positioned.fill(child: draft),
            IgnorePointer(
              ignoring: !pinsInteractive,
              child: ListenableBuilder(
                listenable: transform,
                builder: (context, _) {
                  final scale = transform.value.getMaxScaleOnAxis();
                  final box = pinSize / scale;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      for (final pin in map.pins)
                        if (pin.title.trim().isNotEmpty) _label(pin, scale),
                      for (final pin in map.pins)
                        Positioned(
                          key: Key('map-pin-${pin.id}'),
                          left: _x(pin) * size.width - box / 2,
                          top: _y(pin) * size.height - box,
                          width: box,
                          height: box,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: onTapPin == null ? null : () => onTapPin!(pin),
                            onPanStart: drag ? (_) => onDragStart!(pin) : null,
                            onPanUpdate: drag
                                ? (details) => onDragUpdate?.call(details.delta)
                                : null,
                            onPanEnd: drag ? (_) => onDragEnd?.call(pin) : null,
                            onPanCancel: drag && draggingId == pin.id
                                ? () => onDragEnd?.call(pin)
                                : null,
                            child: FittedBox(
                              child: SizedBox(
                                width: pinSize,
                                height: pinSize,
                                child: PinGlyph(
                                  pin: pin,
                                  showHidden: isDm && pin.visibility.isDmOnly,
                                  lifted: draggingId == pin.id,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _label(MapPin pin, double scale) {
    final custom = pin.hasCustomLabelPosition;
    return Positioned(
      key: Key('map-label-${pin.id}'),
      left: (_x(pin) + (pin.labelOffsetX ?? 0)) * size.width,
      top: (_y(pin) + (pin.labelOffsetY ?? 0)) * size.height,
      child: FractionalTranslation(
        translation: Offset(-0.5, custom ? -0.5 : 0),
        child: Transform.scale(
          scale: 1 / scale,
          alignment: custom ? Alignment.center : Alignment.topCenter,
          child: GestureDetector(
            onTap: onTapPin == null ? null : () => onTapPin!(pin),
            child: PinLabel(text: pin.title),
          ),
        ),
      ),
    );
  }

  double _x(MapPin pin) => draggingId == pin.id ? dragPosition.dx : pin.x;

  double _y(MapPin pin) => draggingId == pin.id ? dragPosition.dy : pin.y;
}
