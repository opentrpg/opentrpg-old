import 'dart:io';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/update/update_installer.dart';

class _BytesAdapter implements HttpClientAdapter {
  _BytesAdapter(this.bytes);

  final List<int> bytes;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async => ResponseBody.fromBytes(bytes, 200);

  @override
  void close({bool force = false}) {}
}

void main() {
  late Directory directory;

  setUp(() => directory = Directory.systemTemp.createTempSync('update-download'));
  tearDown(() => directory.deleteSync(recursive: true));

  Dio dioWith(int length) => Dio()..httpClientAdapter = _BytesAdapter(List.filled(length, 1));

  test('a download shorter than the release size fails with a localized message', () async {
    final path = '${directory.path}/release.bin';

    await expectLater(
      downloadUpdate(dioWith(4), 'https://example.com/release.bin', path, 10, null),
      throwsA(
        isA<StateError>().having(
          (e) => e.message,
          'message',
          'Incomplete download: 4 of 10 bytes.',
        ),
      ),
    );
  });

  test('a download of the release size completes and reports progress', () async {
    final path = '${directory.path}/release.bin';
    final progress = <double>[];

    await downloadUpdate(dioWith(10), 'https://example.com/release.bin', path, 10, progress.add);

    expect(File(path).lengthSync(), 10);
    expect(progress.last, 1);
  });
}
