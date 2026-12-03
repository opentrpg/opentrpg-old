import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/realtime/connection_diagnostics.dart';
import 'package:opentrpg_core/l10n/core_localizations.dart';

import 'helpers/connection_diagnostics_helpers.dart';

void main() {
  late CoreLocalizations l10n;

  setUpAll(() async => l10n = await loadEnglish());

  group('describeResponse', () {
    test('shows status, type and the start of the body of an unexpected response', () {
      final response = Response<Object?>(
        requestOptions: RequestOptions(path: '/health'),
        statusCode: 200,
        data: '<html>\n  <title>Router</title>${'x' * 100}',
        headers: Headers.fromMap({
          'content-type': ['text/html'],
        }),
      );
      final text = describeResponse(response, l10n);
      expect(text, startsWith('HTTP 200 · text/html · "<html> <title>Router</title>'));
      expect(text, endsWith('…"'));
    });

    test('reports the empty body', () {
      final response = Response<Object?>(
        requestOptions: RequestOptions(path: '/x'),
        statusCode: 204,
        data: '',
      );
      expect(describeResponse(response, l10n), 'HTTP 204 · no content-type · empty body');
    });
  });

  group('decodeJsonBody', () {
    test('accepts text, bytes with BOM and already decoded bodies', () {
      const json = '{"negotiateVersion":1,"availableTransports":[]}';
      expect(decodeJsonBody(json), isA<Map<String, dynamic>>());
      expect(decodeJsonBody(utf8.encode('﻿ $json \n')), isA<Map<String, dynamic>>());
      expect(decodeJsonBody({'negotiateVersion': 1}), {'negotiateVersion': 1});
    });

    test('rejects what is not JSON', () {
      expect(() => decodeJsonBody('<html></html>'), throwsFormatException);
      expect(() => decodeJsonBody(''), throwsFormatException);
    });
  });
}
