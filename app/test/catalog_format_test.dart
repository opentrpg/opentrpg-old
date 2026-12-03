import 'package:flutter_test/flutter_test.dart';
import 'package:opentrpg_dnd5e/catalog/domain/catalog_format.dart';

void main() {
  group('format', () {
    test('formatCostCp uses gp, sp and cp', () {
      expect(formatCostCp(100), '1 po');
      expect(formatCostCp(50), '5 pp');
      expect(formatCostCp(250), '2 po 5 pp');
      expect(formatCostCp(1), '1 pc');
      expect(formatCostCp(1500 * 100), '1500 po');
      expect(formatCostCp(0), '0 pc');
      expect(formatCostCp(null), '—');
    });
    test('formatCostCp can use pp and ep', () {
      expect(formatCostCp(1000, allCoins: true), '1 ppt');
      expect(formatCostCp(150, allCoins: true), '1 po 1 pe');
    });
  });
}
