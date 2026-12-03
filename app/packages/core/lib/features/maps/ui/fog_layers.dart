import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/tokens.dart';
import '../data/fog.dart';

const dmFogOpacity = 0.5;

class FogLayer extends StatelessWidget {
  const FogLayer({super.key, required this.fog, required this.opacity});

  final MapFogImage fog;

  final double opacity;

  @override
  Widget build(BuildContext context) {
    final color = context.tokens.obsidian;
    return ColorFiltered(
      colorFilter: ColorFilter.matrix([
        0,
        0,
        0,
        0,
        color.r * 255,
        0,
        0,
        0,
        0,
        color.g * 255,
        0,
        0,
        0,
        0,
        color.b * 255,
        opacity,
        0,
        0,
        0,
        0,
      ]),
      child: Image.memory(
        fog.png,
        fit: BoxFit.fill,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      ),
    );
  }
}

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
