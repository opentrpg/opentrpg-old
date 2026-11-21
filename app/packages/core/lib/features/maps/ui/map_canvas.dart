import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/files/authenticated_image.dart';
import '../../../core/theme/tokens.dart';
import '../data/fog.dart';
import '../data/models.dart';

/// Size of the pin glyph on screen, whatever the zoom.
const pinSize = 40.0;

/// Opacity of the fog for the DM, who sees through it.
const dmFogOpacity = 0.5;

/// A map image at [size] with its fog and its pins, placed by relative x and
/// y so they follow the rendered size, with their labels where the DM placed
/// them. Pins and labels keep their on-screen size whatever the zoom of
/// [transform]. The phone viewer and the map table of the desktop share it.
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

  /// The fog as downloaded, drawn with [fogOpacity].
  final MapFogImage? fog;

  /// Drawn instead of [fog] when given (the mask being painted).
  final Widget? fogOverlay;
  final double fogOpacity;
  final String? draggingId;
  final Offset dragPosition;

  /// False while painting fog: the pins let the strokes through.
  final bool pinsInteractive;

  /// A long press at a point relative to the map (0..1).
  final void Function(double x, double y)? onLongPress;

  /// A tap at a point relative to the map (0..1), outside the pins.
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
              ),
            // Pins keep their on-screen size when zooming, so the layer is
            // rebuilt with the scale of the viewer.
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

  /// The label of [pin]: below the glyph by default, or centred at the
  /// pin's position plus its offset. Like the glyph, it keeps its on-screen
  /// size when zooming.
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

/// The glyph of a pin in its colour, with a crossed eye for the DM when the
/// players do not see it.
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

/// The fog of war over the map image: the grayscale mask drawn in the page
/// colour, with its coverage as alpha (255 = fully covered) times [opacity].
class FogLayer extends StatelessWidget {
  const FogLayer({super.key, required this.fog, required this.opacity});

  final MapFogImage fog;

  /// 1 for the players (opaque), less for the DM, who sees through it.
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final color = context.tokens.obsidian;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix([
        0, 0, 0, 0, color.r * 255, //
        0, 0, 0, 0, color.g * 255,
        0, 0, 0, 0, color.b * 255,
        opacity, 0, 0, 0, 0,
      ]),
      child: Image.memory(
        fog.png,
        fit: BoxFit.fill,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        // A mask the device cannot draw leaves the map uncovered.
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

/// The fog [mask] being painted, redrawn whenever [revision] changes (at
/// most one conversion at a time; the last revision always ends up drawn).
class FogMaskLayer extends StatefulWidget {
  const FogMaskLayer({
    super.key,
    required this.mask,
    required this.revision,
    required this.opacity,
  });

  final FogMask mask;
  final int revision;
  final double opacity;

  @override
  State<FogMaskLayer> createState() => _FogMaskLayerState();
}

class _FogMaskLayerState extends State<FogMaskLayer> {
  ui.Image? _image;
  bool _busy = false;
  bool _again = false;
  Color? _color;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final color = context.tokens.obsidian;
    if (color != _color) {
      _color = color;
      _render();
    }
  }

  @override
  void didUpdateWidget(FogMaskLayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.revision != widget.revision ||
        oldWidget.mask != widget.mask ||
        oldWidget.opacity != widget.opacity) {
      _render();
    }
  }

  void _render() {
    if (_busy) {
      _again = true;
      return;
    }
    _busy = true;
    final mask = widget.mask;
    final color = _color ?? Colors.black;
    final pixels = Uint8List(mask.width * mask.height * 4);
    final r = (color.r * 255).round();
    final g = (color.g * 255).round();
    final b = (color.b * 255).round();
    final alpha = widget.opacity;
    final coverage = mask.pixels;
    for (var i = 0, j = 0; i < coverage.length; i++, j += 4) {
      pixels[j] = r;
      pixels[j + 1] = g;
      pixels[j + 2] = b;
      pixels[j + 3] = (coverage[i] * alpha).round();
    }
    ui.decodeImageFromPixels(pixels, mask.width, mask.height, ui.PixelFormat.rgba8888, (image) {
      _busy = false;
      if (!mounted) {
        image.dispose();
        return;
      }
      final old = _image;
      setState(() => _image = image);
      old?.dispose();
      if (_again) {
        _again = false;
        scheduleMicrotask(_render);
      }
    });
  }

  @override
  void dispose() {
    _image?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final image = _image;
    if (image == null) return const SizedBox.expand(key: Key('map-fog-mask'));
    return RawImage(
      key: const Key('map-fog-mask'),
      image: image,
      fit: BoxFit.fill,
      filterQuality: FilterQuality.medium,
    );
  }
}

/// The name of a pin on the map, on the raised surface of the set.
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
