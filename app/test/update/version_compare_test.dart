import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_core/core/update/version_compare.dart';

void main() {
  test('sorts by major, minor and patch', () {
    expect(compareVersions('0.3.0', '0.2.53'), greaterThan(0));
    expect(compareVersions('0.10.0', '0.9.9'), greaterThan(0));
    expect(compareVersions('1.0.0', '1.0.1'), lessThan(0));
    expect(compareVersions('0.3.0', '0.3.0'), 0);
  });

  test('ignores the v of the tag and the build metadata', () {
    expect(compareVersions('v0.3.0', '0.3.0+41'), 0);
  });

  test('a prerelease is earlier than its version', () {
    expect(compareVersions('0.4.0-beta.1', '0.4.0'), lessThan(0));
    expect(compareVersions('0.4.0', '0.4.0-beta.1'), greaterThan(0));
    expect(compareVersions('0.4.0-beta.2', '0.4.0-beta.1'), greaterThan(0));
  });

  test('missing or non-numeric parts count as 0', () {
    expect(compareVersions('1', '1.0.0'), 0);
    expect(compareVersions('1.x.2', '1.0.2'), 0);
  });
}
