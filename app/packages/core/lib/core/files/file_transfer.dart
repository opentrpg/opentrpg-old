import 'dart:io';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A local file the user picked: its path and its name.
typedef PickedLocalFile = ({String path, String name});

/// Opens the system file picker; [extensions] restricts it (null accepts any
/// file, needed for extensions the system does not know, such as `.otrpg`).
/// A provider so tests can replace it. Resolves to null when the user cancels.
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

/// Reads a picked file whole (small files such as a users JSON). A provider so
/// tests can replace it.
final localFileReaderProvider = Provider<Future<Uint8List> Function(String path)>(
  (ref) =>
      (path) => File(path).readAsBytes(),
);

/// Lets the user choose where to keep [bytes] (the system's save dialog,
/// which also offers the apps to share it with). Resolves to false when the
/// user cancels. A provider so tests can replace it.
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
