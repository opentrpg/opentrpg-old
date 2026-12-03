import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:image_picker/image_picker.dart';
import 'package:opentrpg_core/core/files/files_repository.dart';
import 'package:opentrpg_core/core/files/stored_file.dart';
import 'package:opentrpg_core/features/library/data/library_repository.dart';
import 'package:opentrpg_core/features/library/data/library_storage.dart';
import 'package:opentrpg_core/features/library/data/models.dart';

import 'content_fakes_images.dart';

LibraryDocument makeDocument({
  String id = 'd1',
  String title = 'Reglas básicas',
  LibraryCategory category = LibraryCategory.rules,
  String? description,
  bool isSystem = false,
  int sizeBytes = 2 * 1024 * 1024,
  int? pageCount = 120,
  String? note,
}) => LibraryDocument(
  id: id,
  title: title,
  category: category,
  fileId: 'f-$id',
  url: '/api/v1/files/f-$id',
  description: description,
  fileName: '$id.pdf',
  sizeBytes: sizeBytes,
  pageCount: pageCount,
  isSystem: isSystem,
  note: note,
);

class FakeLibraryRepository implements LibraryRepository {
  FakeLibraryRepository({
    List<LibraryDocument> documents = const [],
    List<String> recommended = const [],
  }) : documents = [...documents],
       recommended = {...recommended};

  final List<LibraryDocument> documents;
  final Set<String> recommended;
  Object? error;
  final List<String> deleted = [];

  @override
  Future<List<LibraryDocument>> list() async {
    if (error != null) throw error!;
    return [...documents];
  }

  @override
  Future<List<LibraryDocument>> campaignDocuments(String campaignId) async => [
    for (final d in documents)
      if (recommended.contains(d.id)) d,
  ];

  @override
  Future<void> recommend(String campaignId, String documentId, {String? note}) async =>
      recommended.add(documentId);

  @override
  Future<void> unrecommend(String campaignId, String documentId) async =>
      recommended.remove(documentId);

  @override
  Future<void> delete(String id) async {
    deleted.add(id);
    documents.removeWhere((d) => d.id == id);
  }

  @override
  Future<LibraryDocument> create({
    required String title,
    String? description,
    required LibraryCategory category,
    required String fileId,
  }) => throw UnimplementedError();
}

class FakeLibraryStorage implements LibraryStorage {
  FakeLibraryStorage([Set<String> downloaded = const {}]) : downloaded = {...downloaded};

  final Set<String> downloaded;

  @override
  Future<File> fileFor(String documentId) async => File('/fake/library/$documentId.pdf');

  @override
  Future<bool> exists(String documentId) async => downloaded.contains(documentId);

  @override
  Future<Set<String>> downloadedIds() async => {...downloaded};

  @override
  Future<void> delete(String documentId) async => downloaded.remove(documentId);
}

class FakeFilesRepository implements FilesRepository {
  FakeFilesRepository({this.storage});

  final FakeLibraryStorage? storage;
  final List<({String fileName, FileKind kind, String? campaignId, String? characterId})> uploads =
      [];
  final List<String> downloads = [];
  Object? uploadError;

  @override
  Future<StoredFile> upload({
    required String filePath,
    required String fileName,
    required FileKind kind,
    String? campaignId,
    String? characterId,
    String? contentType,
    void Function(int sent, int total)? onProgress,
    CancelToken? cancelToken,
  }) async {
    if (uploadError != null) throw uploadError!;
    uploads.add((fileName: fileName, kind: kind, campaignId: campaignId, characterId: characterId));
    onProgress?.call(1, 1);
    final id = 'up${uploads.length}';
    return StoredFile(
      id: id,
      fileName: fileName,
      contentType: contentType ?? 'image/png',
      sizeBytes: 10,
      url: filePath.isEmpty ? '' : '/api/v1/files/$id',
    );
  }

  @override
  Future<void> download(
    String url,
    File target, {
    void Function(double progress)? onProgress,
    CancelToken? cancelToken,
  }) async {
    downloads.add(url);
    onProgress?.call(0.5);
    storage?.downloaded.add(target.uri.pathSegments.last.replaceFirst('.pdf', ''));
  }

  @override
  Future<Uint8List> fetchBytes(String url) async => tinyPng;
}

class FakeImagePicker implements ImagePicker {
  @override
  Future<XFile?> pickImage({
    required ImageSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
    CameraDevice preferredCameraDevice = CameraDevice.rear,
    bool requestFullMetadata = true,
  }) async => XFile('/fake/retrato.png', name: 'retrato.png');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
