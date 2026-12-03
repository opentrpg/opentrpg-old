import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/features/sessions/domain/session_dates.dart';

void main() {
  const es = Locale('es');
  const en = Locale('en');
  final moment = DateTime(2026, 10, 10, 20);

  group('English', () {
    test('short date time', () {
      expect(formatShortDateTime(moment, en), 'Sat, Oct 10, 2026 20:00');
    });
    test('long date time', () {
      expect(formatLongDateTime(moment, en), 'Saturday, October 10, 2026 20:00');
    });
    test('date and month', () {
      expect(formatDate(moment, en), 'Oct 10, 2026');
      expect(formatMonth(moment, en), 'October 2026');
    });
    test('numeric', () {
      expect(formatNumericDate(DateTime(2026, 3, 14), en), '3/14/2026');
      expect(formatNumericDateTime(moment, en), '10/10/2026 20:00');
    });
    test('defaults to the device locale', () {
      expect(formatDate(moment), 'Oct 10, 2026');
    });
  });

  group('Spanish', () {
    test('short date time', () {
      expect(formatShortDateTime(moment, es), 'sáb 10 oct 2026 · 20:00');
    });
    test('long date time', () {
      expect(formatLongDateTime(moment, es), 'Sábado 10 de octubre de 2026, 20:00');
    });
    test('date and month', () {
      expect(formatDate(moment, es), '10 oct 2026');
      expect(formatMonth(moment, es), 'Octubre 2026');
    });
    test('numeric', () {
      expect(formatNumericDate(DateTime(2026, 3, 14), es), '14/03/2026');
      expect(formatNumericDateTime(moment, es), '10/10/2026 20:00');
    });
  });
}
