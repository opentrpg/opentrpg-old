import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:opentrpg_core/core/files/file_transfer.dart';
import 'package:opentrpg_core/core/projector/table_projector.dart';
import 'package:opentrpg_core/core/storage/local_preferences.dart';
import 'package:opentrpg_core/core/ui/app_message.dart';

import '../../l10n/dnd5e_l10n.dart';
import 'projector_image_scene.dart';

mixin ProjectorImagesActions<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  String get campaignId;

  static const extensions = ['png', 'jpg', 'jpeg', 'webp', 'gif', 'bmp'];
  static const maxImages = 40;

  late List<ProjectorImage> images = load();
  String? showing;

  String get prefsKey => 'table.$campaignId.projectorImages';

  List<ProjectorImage> load() {
    final raw = ref.read(localPreferencesProvider)?.getString(prefsKey);
    if (raw == null) return [];
    try {
      return [
        for (final e in jsonDecode(raw) as List)
          if (e case {'path': final String path, 'name': final String name})
            (path: path, name: name),
      ];
    } on Object {
      return [];
    }
  }

  void save() {
    unawaited(
      ref
          .read(localPreferencesProvider)
          ?.setString(
            prefsKey,
            jsonEncode([
              for (final i in images) {'path': i.path, 'name': i.name},
            ]),
          ),
    );
  }

  Future<void> add() async {
    final picked = await ref.read(localFilePickerProvider)(extensions: extensions);
    if (picked == null || !mounted) return;
    setState(() {
      images = [
        (path: picked.path, name: title(picked.name)),
        for (final i in images)
          if (i.path != picked.path) i,
      ].take(maxImages).toList();
    });
    save();
  }

  void remove(ProjectorImage image) {
    setState(
      () => images = [
        for (final i in images)
          if (i.path != image.path) i,
      ],
    );
    save();
  }

  static String title(String fileName) {
    final dot = fileName.lastIndexOf('.');
    return (dot > 0 ? fileName.substring(0, dot) : fileName)
        .replaceAll(RegExp('[_-]+'), ' ')
        .trim();
  }

  Future<void> show(ProjectorImage image) async {
    final l = context.l5e;
    final projector = ref.read(tableProjectorProvider.notifier);
    if (!projector.available) {
      showAppMessage(context, l.projectorImagesDesktopOnly);
      return;
    }
    final state = ref.read(tableProjectorProvider);
    if (!state.open) {
      showAppMessage(context, l.projectorImagesOff, key: const Key('projector-images-off'));
      return;
    }
    final id = '$projectorImagePrefix${image.path}';
    if (state.live?.mapId == id && !state.paused) {
      await hide(image);
      return;
    }
    if (state.live case final live? when !live.mapId.startsWith(projectorImagePrefix)) {
      ref.read(sceneBeforeImageProvider.notifier).remember(live);
    }
    setState(() => showing = image.path);
    try {
      final Uint8List bytes = await ref.read(localFileReaderProvider)(image.path);
      final size = await sizeOf(bytes);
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
      if (mounted) {
        showAppMessage(
          context,
          l.projectorImagesShown(image.name),
          key: const Key('projector-image-shown'),
        );
      }
    } on Object {
      if (mounted) showAppMessage(context, l.projectorImagesOpenError(image.name));
    } finally {
      if (mounted) setState(() => showing = null);
    }
  }

  Future<void> hide(ProjectorImage image) async {
    final l = context.l5e;
    final projector = ref.read(tableProjectorProvider.notifier);
    final before = ref.read(sceneBeforeImageProvider);
    try {
      if (before != null) {
        await projector.bringToTable(before);
      } else {
        await projector.togglePause();
      }
      ref.read(sceneBeforeImageProvider.notifier).remember(null);
      if (mounted) {
        showAppMessage(
          context,
          before == null
              ? l.projectorImagesRemoved(image.name)
              : l.projectorImagesBack(before.mapName),
          key: const Key('projector-image-hidden'),
        );
      }
    } on Object {
      if (mounted) showAppMessage(context, l.projectorImagesRemoveError(image.name));
    }
  }

  static Future<Size> sizeOf(Uint8List bytes) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    final descriptor = await ui.ImageDescriptor.encoded(buffer);
    final size = Size(descriptor.width.toDouble(), descriptor.height.toDouble());
    descriptor.dispose();
    buffer.dispose();
    if (size.width <= 0 || size.height <= 0) throw const FormatException('empty image');
    return size;
  }
}
