import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

typedef PickedLocalFile = ({String path, String name});

typedef LocalFilePicker = Future<PickedLocalFile?> Function({List<String>? extensions});

final localFilePickerProvider = Provider<LocalFilePicker>(
  (ref) => ({List<String>? extensions}) async {
    final picked = await FilePicker.pickFile(
      type: extensions == null ? FileType.any : FileType.custom,
      allowedExtensions: extensions,
    );
    final path = picked?.path;
    if (picked == null || path == null) return null;
    return (path: path, name: picked.name);
  },
);

final localFileReaderProvider = Provider<Future<Uint8List> Function(String path)>(
  (ref) =>
      (path) => File(path).readAsBytes(),
);

typedef FileSaver = Future<bool> Function({
  required String fileName,
  required Uint8List bytes,
  String mimeType,
});

final fileSaverProvider = Provider<FileSaver>(
  (ref) =>
      ({
        required String fileName,
        required Uint8List bytes,
        String mimeType = 'application/octet-stream',
      }) async {
        final uri = await FilePicker.saveFile(fileName: fileName, bytes: bytes, mimeType: mimeType);
        return uri != null;
      },
);
