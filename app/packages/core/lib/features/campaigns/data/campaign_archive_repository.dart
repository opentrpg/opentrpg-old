import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../domain/campaign_archive.dart';

/// Progress of a transfer: bytes done and total (-1 when unknown).
typedef TransferProgress = void Function(int done, int total);

/// Export and import of whole campaigns as `.otrpg` archives (phase 39B).
class CampaignArchiveRepository {
  CampaignArchiveRepository(this._client);

  final ApiClient _client;

  static const importPath = '/api/v1/campaigns/import';

  /// The archive of the campaign (owner of the campaign or administrator).
  Future<Uint8List> export(String campaignId, {TransferProgress? onProgress}) async {
    final response = await _client.dio.get<List<int>>(
      '/api/v1/campaigns/$campaignId/export',
      options: Options(responseType: ResponseType.bytes),
      onReceiveProgress: onProgress,
    );
    return Uint8List.fromList(response.data ?? const []);
  }

  /// What importing the archive at [filePath] would create; writes nothing.
  Future<CampaignArchivePreview> preview(String filePath, {TransferProgress? onProgress}) async =>
      CampaignArchivePreview.fromJson(
        await _upload(filePath, {'dryRun': true}, onProgress: onProgress),
      );

  /// Creates a new campaign from the archive; [allowMissingPacks] confirms it
  /// even if this server lacks some of its content packs.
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
    // A multipart body can be sent only once, so it is rebuilt per attempt.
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
      // The interceptor refreshes the token on a 401 but cannot replay a
      // consumed multipart body; one more attempt uses the new token.
      final replayFailed = error.error is StateError;
      if (error.response?.statusCode != 401 && !replayFailed) rethrow;
      return (await send()).data!;
    }
  }
}

final campaignArchiveRepositoryProvider = Provider<CampaignArchiveRepository>(
  (ref) => CampaignArchiveRepository(ref.watch(apiClientProvider)),
);
