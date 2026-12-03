import 'dart:io';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/files/authenticated_image.dart';
import 'package:opentrpg_core/core/files/file_disk_cache.dart';
import 'package:opentrpg_core/core/files/files_repository.dart';
import 'package:opentrpg_core/core/files/stored_file.dart';
import 'package:opentrpg_core/core/network/api_client.dart';
import 'package:opentrpg_core/core/network/api_error.dart';

import 'helpers/content_fakes.dart';
import 'helpers/fakes.dart';
import 'helpers/item_fakes.dart';

import 'lore_maps_library_adapters_fixtures.dart';

void main() {
  group('images and files', () {
    testWidgets('AuthenticatedImage shows the error and retries when tapped', (tester) async {
      var calls = 0;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fileBytesLoaderProvider.overrideWithValue((url) async {
              calls++;
              throw dioError(401);
            }),
          ],
          child: const MaterialApp(
            home: Scaffold(
              body: AuthenticatedImage(url: '/api/v1/files/abc', width: 200, height: 100),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(calls, 1);
      expect(find.byKey(const Key('image-retry')), findsOneWidget);
      expect(find.text('No se pudo cargar. Toca para reintentar'), findsOneWidget);

      await tester.tap(find.byKey(const Key('image-retry')));
      await tester.pumpAndSettle();
      expect(calls, 2);
    });

    testWidgets('AuthenticatedImage asks the session loader for the relative URL', (tester) async {
      final requested = <String>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            fileBytesLoaderProvider.overrideWithValue((url) async {
              requested.add(url);
              return tinyPng;
            }),
          ],
          child: const MaterialApp(
            home: Scaffold(body: AuthenticatedImage(url: '/api/v1/files/xyz')),
          ),
        ),
      );
      await tester.pump();
      expect(requested, ['/api/v1/files/xyz']);
    });

    test('URL, type and size helpers', () {
      expect(
        resolveFileUrl('http://trpg.example.com:8080/', '/api/v1/files/a'),
        'http://trpg.example.com:8080/api/v1/files/a',
      );
      expect(
        resolveFileUrl('http://trpg.example.com', 'https://otro.example.com/x'),
        'https://otro.example.com/x',
      );
      expect(contentTypeForFileName('Mapa.PNG'), 'image/png');
      expect(contentTypeForFileName('a.jpeg'), 'image/jpeg');
      expect(contentTypeForFileName('libro.pdf'), 'application/pdf');
      expect(contentTypeForFileName('raro'), 'application/octet-stream');
      expect(formatFileSize(512), '512 B');
      expect(formatFileSize(1536), '1,5 KB');
      expect(formatFileSize(3 * 1024 * 1024), '3,0 MB');
      expect(
        FileDiskCache.keyFor('/api/v1/files/0f8fad5b-d9cb-469f-a165-70867728950e'),
        '0f8fad5b-d9cb-469f-a165-70867728950e',
      );
      expect(FileDiskCache.keyFor('/otra/ruta?x=1'), hasLength(64));
    });

    test('describeContentError: 413, 403 and the detail of a 400', () {
      expect(describeContentError(dioError(413)), 'The file exceeds the maximum allowed size.');
      expect(describeContentError(dioError(403)), 'You do not have permission to do that.');
      expect(
        describeContentError(dioProblem(400, 'El icono no es válido.')),
        'El icono no es válido.',
      );
      expect(describeContentError(dioError(null)), networkErrorMessage);
    });

    test('upload sends multipart with kind, campaignId and characterId', () async {
      final adapter = CaptureAdapter();
      final repository = FilesRepository(
        ApiClient(
          baseUrl: testServerUrl,
          dio: Dio(BaseOptions(baseUrl: testServerUrl))..httpClientAdapter = adapter,
        ),
      );
      final dir = await Directory.systemTemp.createTemp('upload_test');
      addTearDown(() => dir.delete(recursive: true));
      final file = File('${dir.path}/retrato.png')..writeAsBytesSync(tinyPng);

      final stored = await repository.upload(
        filePath: file.path,
        fileName: 'retrato.png',
        kind: FileKind.portrait,
        campaignId: 'c1',
        characterId: 'ch1',
      );

      expect(stored.id, 'f1');
      expect(stored.url, '/api/v1/files/f1');
      final request = adapter.requests.single;
      expect(request.method, 'POST');
      expect(request.path, '/api/v1/files');
      final form = request.data as FormData;
      expect(
        {for (final f in form.fields) f.key: f.value},
        {'kind': 'Portrait', 'campaignId': 'c1', 'characterId': 'ch1'},
      );
      expect(form.files.single.key, 'file');
      expect(form.files.single.value.filename, 'retrato.png');
      expect(form.files.single.value.contentType.toString(), 'image/png');
    });
  });
}
