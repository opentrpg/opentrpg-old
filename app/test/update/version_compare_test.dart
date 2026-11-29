import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/update/version_compare.dart';

void main() {
  test('ordena por mayor, menor y parche', () {
    expect(compareVersions('0.3.0', '0.2.53'), greaterThan(0));
    expect(compareVersions('0.10.0', '0.9.9'), greaterThan(0));
    expect(compareVersions('1.0.0', '1.0.1'), lessThan(0));
    expect(compareVersions('0.3.0', '0.3.0'), 0);
  });

  test('ignora la v del tag y los metadatos de build', () {
    expect(compareVersions('v0.3.0', '0.3.0+41'), 0);
  });

  test('una prerelease es anterior a su versión', () {
    expect(compareVersions('0.4.0-beta.1', '0.4.0'), lessThan(0));
    expect(compareVersions('0.4.0', '0.4.0-beta.1'), greaterThan(0));
    expect(compareVersions('0.4.0-beta.2', '0.4.0-beta.1'), greaterThan(0));
  });

  test('las partes que faltan o no son números cuentan como 0', () {
    expect(compareVersions('1', '1.0.0'), 0);
    expect(compareVersions('1.x.2', '1.0.2'), 0);
  });
}
