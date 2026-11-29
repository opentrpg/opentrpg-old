import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/update/app_release.dart';
import 'package:opentrpg_core/core/update/github_releases_repository.dart';

class _JsonAdapter implements HttpClientAdapter {
  _JsonAdapter(this.body);

  final Object body;
  RequestOptions? request;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    request = options;
    return ResponseBody.fromString(
      jsonEncode(body),
      200,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

Map<String, dynamic> _release(String tag, {bool draft = false, bool prerelease = false}) => {
  'tag_name': tag,
  'draft': draft,
  'prerelease': prerelease,
  'body': 'Notas de $tag',
  'html_url': 'https://github.com/opentrpg/opentrpg/releases/tag/$tag',
  'published_at': '2026-11-29T10:00:00Z',
  'assets': [
    {
      'name': 'opentrpg-${tag.substring(1)}.apk',
      'browser_download_url': 'https://x/$tag.apk',
      'size': 2048,
    },
    {
      'name': 'opentrpg-desktop-${tag.substring(1)}-x86_64.AppImage',
      'browser_download_url': 'https://x/$tag.AppImage',
      'size': 4096,
    },
  ],
};

void main() {
  GitHubReleasesRepository repository(_JsonAdapter adapter, String? suffix) =>
      GitHubReleasesRepository(Dio()..httpClientAdapter = adapter, assetSuffix: suffix);

  test('pide las releases públicas del proyecto', () async {
    final adapter = _JsonAdapter([_release('v0.3.0')]);
    await repository(adapter, '.apk').latest();
    expect(
      adapter.request!.uri.toString(),
      startsWith('https://api.github.com/repos/opentrpg/opentrpg/releases'),
    );
  });

  test('elige la versión más alta y deja fuera los borradores', () async {
    final adapter = _JsonAdapter([
      _release('v0.9.0', draft: true),
      _release('v0.2.53'),
      _release('v0.3.0', prerelease: true),
    ]);
    final latest = await repository(adapter, '.apk').latest();
    expect(latest!.version, '0.3.0');
    expect(latest.notes, 'Notas de v0.3.0');
    expect(latest.publishedAt, DateTime.utc(2026, 11, 29, 10));
  });

  test('toma el archivo de la plataforma', () async {
    final releases = [_release('v0.3.0')];
    final apk = await repository(_JsonAdapter(releases), '.apk').latest();
    final appImage = await repository(_JsonAdapter(releases), '.AppImage').latest();
    expect(apk!.downloadUrl, 'https://x/v0.3.0.apk');
    expect(apk.sizeBytes, 2048);
    expect(appImage!.downloadUrl, 'https://x/v0.3.0.AppImage');
  });

  test('sin archivo para la plataforma queda la página de la release', () async {
    final latest = await repository(_JsonAdapter([_release('v0.3.0')]), null).latest();
    expect(latest!.downloadUrl, isNull);
    expect(latest.pageUrl, 'https://github.com/opentrpg/opentrpg/releases/tag/v0.3.0');
  });

  test('sin releases no hay nada', () async {
    expect(await repository(_JsonAdapter([]), '.apk').latest(), isNull);
  });

  test('formato del tamaño', () {
    expect(formatReleaseSize(25 * 1024 * 1024), '25,0 MB');
    expect(formatReleaseSize(1500), '2 KB');
    expect(formatReleaseSize(0), '');
  });
}
