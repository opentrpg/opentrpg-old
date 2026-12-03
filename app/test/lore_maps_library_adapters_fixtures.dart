import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/files/external_file_opener.dart';

import 'helpers/content_fakes.dart';

class CaptureAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    return ResponseBody.fromString(
      jsonEncode({
        'id': 'f1',
        'fileName': 'retrato.png',
        'contentType': 'image/png',
        'sizeBytes': tinyPng.length,
        'url': '/api/v1/files/f1',
      }),
      201,
      headers: {
        Headers.contentTypeHeader: ['application/json'],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class FogAdapter implements HttpClientAdapter {
  final List<RequestOptions> requests = [];
  (int, Uint8List, String?)? next;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add(options);
    final answer = next;
    if (answer == null) {
      throw DioException.connectionError(requestOptions: options, reason: 'no network');
    }
    final (status, body, etag) = answer;
    return ResponseBody.fromBytes(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: ['image/png'],
        if (etag != null) 'etag': [etag],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

class FakeExternalOpener implements ExternalFileOpener {
  FakeExternalOpener(this.result);

  final ExternalOpenResult result;
  final opened = <(String, String?)>[];

  @override
  Future<ExternalOpenResult> open(String path, {String? mimeType}) async {
    opened.add((path, mimeType));
    return result;
  }
}
