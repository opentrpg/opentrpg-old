import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/server/app_session_epoch.dart';
import '../../../core/catalog/catalog_sources.dart';
import '../domain/content_pack.dart';
import '../domain/content_pack_report.dart';
import 'content_packs_repository.dart';

class ContentPacksController extends AsyncNotifier<List<ContentPack>> {
  ContentPacksRepository get _repository => ref.read(contentPacksRepositoryProvider);

  @override
  Future<List<ContentPack>> build() {
    ref.watch(appSessionEpochProvider);
    return _repository.list();
  }

  Future<void> reload() async {
    state = await AsyncValue.guard(_repository.list);
  }

  Future<ContentPackReport> preview({
    required String filePath,
    required String fileName,
    void Function(int sent, int total)? onProgress,
  }) => _repository.preview(filePath: filePath, fileName: fileName, onProgress: onProgress);

  Future<ContentPackImportResult> import({
    required String filePath,
    required String fileName,
    bool confirm = false,
    void Function(int sent, int total)? onProgress,
  }) async {
    final result = await _repository.import(
      filePath: filePath,
      fileName: fileName,
      confirm: confirm,
      onProgress: onProgress,
    );
    await _refresh();
    return result;
  }

  Future<void> delete(String id) async {
    await _repository.delete(id);
    await _refresh();
  }

  Future<void> _refresh() async {
    ref.read(catalogRevisionProvider.notifier).bump();
    await reload();
  }
}

final contentPacksControllerProvider =
    AsyncNotifierProvider.autoDispose<ContentPacksController, List<ContentPack>>(
      ContentPacksController.new,
      retry: (retryCount, error) => null,
    );

List<String> contentPackErrors(Object error) {
  if (error is! DioException || error.response?.statusCode != 400) return const [];
  final data = error.response?.data;
  if (data is! Map) return const [];
  final errors = data['errors'];
  if (errors is List) {
    return [
      for (final e in errors)
        if (e != null && e.toString().trim().isNotEmpty) e.toString().trim(),
    ];
  }
  if (errors is Map) {
    return [
      for (final entry in errors.entries)
        if (entry.value is List)
          for (final message in entry.value as List) '${entry.key}: $message'
        else if (entry.value != null)
          '${entry.key}: ${entry.value}',
    ];
  }
  return const [];
}
