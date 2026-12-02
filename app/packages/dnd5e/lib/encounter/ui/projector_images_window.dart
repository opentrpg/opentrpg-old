import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/files/file_transfer.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/theme/tokens.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

/// An image of this computer the DM keeps at hand for the table.
typedef ProjectorImage = ({String path, String name});

/// The scene of the projector that shows [image] whole (no fog, no pins).
const projectorImagePrefix = 'image:';

/// "Imágenes" of the bar of the table: pictures of this computer (characters,
/// objects, buildings...) the DM shows on the projector. The list is kept on
/// this device for the campaign; nothing goes to the server.
class ProjectorImagesWindow extends ConsumerStatefulWidget {
  const ProjectorImagesWindow({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<ProjectorImagesWindow> createState() => _ProjectorImagesWindowState();
}

class _ProjectorImagesWindowState extends ConsumerState<ProjectorImagesWindow> {
  static const _extensions = ['png', 'jpg', 'jpeg', 'webp', 'gif', 'bmp'];
  static const _maxImages = 40;

  late List<ProjectorImage> _images = _load();
  String? _showing;

  String get _prefsKey => 'table.${widget.campaignId}.projectorImages';

  List<ProjectorImage> _load() {
    final raw = ref.read(localPreferencesProvider)?.getString(_prefsKey);
    if (raw == null) return [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          if (e case {'path': final String path, 'name': final String name}) (path: path, name: name),
      ];
    } on Object {
      return [];
    }
  }

  void _save() {
    unawaited(
      ref
          .read(localPreferencesProvider)
          ?.setString(_prefsKey, jsonEncode([for (final i in _images) {'path': i.path, 'name': i.name}])),
    );
  }

  Future<void> _add() async {
    final picked = await ref.read(localFilePickerProvider)(extensions: _extensions);
    if (picked == null || !mounted) return;
    setState(() {
      _images = [
        (path: picked.path, name: _title(picked.name)),
        for (final i in _images)
          if (i.path != picked.path) i,
      ].take(_maxImages).toList();
    });
    _save();
  }

  void _remove(ProjectorImage image) {
    setState(() => _images = [for (final i in _images) if (i.path != image.path) i]);
    _save();
  }

  /// "dragon_rojo.png" → "dragon rojo".
  static String _title(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return (dot > 0 ? fileName.substring(0, dot) : fileName).replaceAll(RegExp('[_-]+'), ' ').trim();
  }

  Future<void> _show(ProjectorImage image) async {
    final projector = ref.read(tableProjectorProvider.notifier);
    if (!projector.available) {
      showAppMessage(context, 'El proyector solo está en la app de escritorio.');
      return;
    }
    setState(() => _showing = image.path);
    try {
      final Uint8List bytes = await ref.read(localFileReaderProvider)(image.path);
      final size = await _sizeOf(bytes);
      await projector.bringToTable(
        TableScene(
          mapId: '$projectorImagePrefix${image.path}',
          mapName: image.name,
          aspectRatio: size.width / size.height,
          image: bytes,
          view: const Rect.fromLTWH(0, 0, 1, 1),
          signature: '$projectorImagePrefix${image.path}',
        ),
      );
      if (mounted) showAppMessage(context, 'En la mesa: ${image.name}', key: const Key('projector-image-shown'));
    } on Object {
      if (mounted) showAppMessage(context, 'No se pudo abrir ${image.name}. ¿Se movió o se borró el archivo?');
    } finally {
      if (mounted) setState(() => _showing = null);
    }
  }

  static Future<Size> _sizeOf(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final size = Size(descriptor.width.toDouble(), descriptor.height.toDouble());
    descriptor.dispose();
    buffer.dispose();
    if (size.width <= 0 || size.height <= 0) throw const FormatException('imagen vacía');
    return size;
  }

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    final projector = ref.watch(tableProjectorProvider);
    final live = projector.open && !projector.paused ? projector.live?.mapId : null;
    return Column(
      key: const Key('projector-images'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: OutlinedButton.icon(
            key: const Key('projector-images-add'),
            onPressed: _add,
            icon: const Icon(Icons.add_photo_alternate_outlined),
            label: const Text('Agregar imagen de la compu'),
          ),
        ),
        Expanded(
          child: _images.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Sumá retratos, objetos o lugares para mostrarlos en el proyector con un clic.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(color: tokens.boneMuted),
                    ),
                  ),
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 160,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: _images.length,
                  itemBuilder: (context, i) {
                    final image = _images[i];
                    return _ImageTile(
                      key: Key('projector-image-$i'),
                      image: image,
                      live: live == '$projectorImagePrefix${image.path}',
                      busy: _showing == image.path,
                      onShow: () => unawaited(_show(image)),
                      onRemove: () => _remove(image),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

class _ImageTile extends StatelessWidget {
  const _ImageTile({
    super.key,
    required this.image,
    required this.live,
    required this.busy,
    required this.onShow,
    required this.onRemove,
  });

  final ProjectorImage image;
  final bool live;
  final bool busy;
  final VoidCallback onShow;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final theme = Theme.of(context);
    return Tooltip(
      message: live ? '${image.name} (en la mesa)' : 'Mostrar ${image.name} en el proyector',
      child: Material(
        color: tokens.stoneRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
          side: BorderSide(color: live ? tokens.arcane : tokens.rune, width: live ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: busy ? null : onShow,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      File(image.path),
                      fit: BoxFit.cover,
                      cacheWidth: 320,
                      errorBuilder: (_, _, _) =>
                          Center(child: Icon(Icons.broken_image_outlined, color: tokens.boneMuted)),
                    ),
                    if (busy) const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: IconButton.filledTonal(
                        tooltip: 'Quitar de la lista',
                        visualDensity: VisualDensity.compact,
                        iconSize: 16,
                        onPressed: onRemove,
                        icon: const Icon(Icons.close),
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
                child: Text(
                  image.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: live ? tokens.arcaneText : tokens.bone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
