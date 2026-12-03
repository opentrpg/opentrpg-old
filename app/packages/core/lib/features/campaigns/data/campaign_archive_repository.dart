import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/campaign_archive.dart';

typedef TransferProgress = void Function(int done, int total);

class CampaignArchiveRepository {
  CampaignArchiveRepository(this._client);

  final ApiClient _client;

  static const importPath = '/api/v1/campaigns/import';

  Future<Uint8List> export(String campaignId, {TransferProgress? onProgress}) async {
    final response = await _client.dio.get<List<int>>(
      '/api/v1/campaigns/$campaignId/export',
      options: Options(responseType: ResponseType.bytes),
      onReceiveProgress: onProgress,
    );
    return Uint8List.fromList(response.data ?? const []);
  }

  Future<CampaignArchivePreview> preview(String filePath, {TransferProgress? onProgress}) async =>
      CampaignArchivePreview.fromJson(
        await _upload(filePath, {'dryRun': true}, onProgress: onProgress),
      );

  Future<CampaignArchiveImportResult> import(
    String filePath, {
    required bool allowMissingPacks,
    TransferProgress? onProgress,
  }) async => CampaignArchiveImportResult.fromJson(
    await _upload(filePath, {
      'dryRun': false,
      'allowMissingPacks': allowMissingPacks,
    }, onProgress: onProgress),
  );

  Future<Map<String, dynamic>> _upload(
    String filePath,
    Map<String, Object> query, {
    TransferProgress? onProgress,
  }) async {
    Future<Response<Map<String, dynamic>>> send() async => _client.dio.post<Map<String, dynamic>>(
      importPath,
      queryParameters: query,
      data: FormData.fromMap({
        'file': await MultipartFile.fromFile(
          filePath,
          filename: 'campana.otrpg',
          contentType: DioMediaType.parse('application/zip'),
        ),
      }),
      onSendProgress: onProgress,
    );

    try {
      return (await send()).data!;
    } on DioException catch (error) {
      final replayFailed = error.error is StateError;
      if (error.response?.statusCode != 401 && !replayFailed) rethrow;
      return (await send()).data!;
    }
  }
}

final campaignArchiveRepositoryProvider = Provider<CampaignArchiveRepository>(
  (ref) => CampaignArchiveRepository(ref.watch(apiClientProvider)),
);
